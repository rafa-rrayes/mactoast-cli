import Cocoa
import SwiftUI
import AVFoundation

class AppDelegate: NSObject, NSApplicationDelegate {

    var window: NSWindow?
    var audioPlayer: AVAudioPlayer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        let action = ToastConfig.fromCommandLine()

        switch action {
        case .printHelp:
            ToastConfig.printHelp()
            NSApp.terminate(nil)
        case .printVersion:
            print("mactoast \(mactoastVersion)")
            NSApp.terminate(nil)
        case .showToast(var config):
            autoSizeIfNeeded(&config)
            showToast(config: config)
        }
    }

    private func autoSizeIfNeeded(_ config: inout ToastConfig) {
        let hasExplicitWidth = config.width != nil
        let hasExplicitHeight = config.height != nil

        if hasExplicitWidth && hasExplicitHeight {
            return
        }

        let padding: CGFloat = 40
        let verticalPadding: CGFloat = 24
        let iconWidth: CGFloat = config.icon != nil ? (config.fontSize + 4) + 12 : 0

        let messageFont = NSFont.systemFont(ofSize: config.fontSize, weight: .medium)
        let availableTextWidth = config.maxWidth - padding - iconWidth

        if let title = config.title {
            let titleFont = NSFont.systemFont(ofSize: config.fontSize + 2, weight: .bold)
            let titleSize = measureText(title, font: titleFont, maxWidth: availableTextWidth)
            let messageSize = measureText(config.message, font: messageFont, maxWidth: availableTextWidth)

            let contentWidth = max(titleSize.width, messageSize.width) + padding + iconWidth
            let contentHeight = titleSize.height + messageSize.height + 4 + verticalPadding

            if !hasExplicitWidth {
                config.width = min(config.maxWidth, max(config.minWidth, ceil(contentWidth)))
            }
            if !hasExplicitHeight {
                config.height = max(50, ceil(contentHeight))
            }
        } else {
            let messageSize = measureText(config.message, font: messageFont, maxWidth: availableTextWidth)

            let contentWidth = messageSize.width + padding + iconWidth
            let contentHeight = messageSize.height + verticalPadding

            if !hasExplicitWidth {
                config.width = min(config.maxWidth, max(config.minWidth, ceil(contentWidth)))
            }
            if !hasExplicitHeight {
                config.height = max(44, ceil(contentHeight))
            }
        }

        if let h = config.height {
            config.cornerRadius = min(16, h / 2 - 2)
        }
    }

    private func measureText(_ text: String, font: NSFont, maxWidth: CGFloat) -> CGSize {
        let attrString = NSAttributedString(string: text, attributes: [.font: font])
        let rect = attrString.boundingRect(
            with: NSSize(width: maxWidth, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading]
        )
        return rect.size
    }

    private func showToast(config: ToastConfig) {
        let toastWidth = config.width ?? 280
        let toastHeight = config.height ?? 80

        let contentView = ToastView(
            message: config.message,
            title: config.title,
            fontSize: config.fontSize,
            backgroundColor: config.backgroundColor,
            textColor: config.textColor,
            cornerRadius: config.cornerRadius,
            width: toastWidth,
            height: toastHeight,
            icon: config.icon,
            clickToDismiss: config.clickToDismiss,
            onTap: config.clickToDismiss ? { [weak self] in
                self?.dismissToast(fadeOutDuration: config.fadeOutDuration)
            } : nil
        )

        let hostingController = NSHostingController(rootView: contentView)

        let toastSize = NSSize(width: toastWidth, height: toastHeight)
        let margin: CGFloat = 32

        if let soundPath = config.sound {
            playSound(path: soundPath)
        }

        guard let screen = NSScreen.main ?? NSScreen.screens.first else {
            NSApp.terminate(nil)
            return
        }

        let vf = screen.visibleFrame
        var origin: CGPoint

        switch config.position {
        case .bottomRight:
            origin = CGPoint(
                x: vf.maxX - toastSize.width - margin,
                y: vf.minY + margin
            )
        case .bottomLeft:
            origin = CGPoint(
                x: vf.minX + margin,
                y: vf.minY + margin
            )
        case .topRight:
            origin = CGPoint(
                x: vf.maxX - toastSize.width - margin,
                y: vf.maxY - toastSize.height - margin
            )
        case .topLeft:
            origin = CGPoint(
                x: vf.minX + margin,
                y: vf.maxY - toastSize.height - margin
            )
        case .center:
            origin = CGPoint(
                x: vf.midX - toastSize.width / 2,
                y: vf.midY - toastSize.height / 2
            )
        }

        if let x = config.x {
            origin.x = x
        }
        if let y = config.y {
            origin.y = y
        }

        let frame = NSRect(origin: origin, size: toastSize)

        let panel = ToastPanel(
            contentRect: frame,
            contentViewController: hostingController,
            clickToDismiss: config.clickToDismiss
        )

        if let levelStr = config.windowLevel {
            switch levelStr.lowercased() {
            case "normal": panel.level = .normal
            case "floating": panel.level = .floating
            case "status": panel.level = .statusBar
            case "modal": panel.level = .modalPanel
            case "max", "screensaver": panel.level = .screenSaver
            default: panel.level = .screenSaver
            }
        }

        hostingController.view.frame = NSRect(origin: .zero, size: toastSize)

        panel.alphaValue = 0
        panel.orderFrontRegardless()
        self.window = panel
        self.window?.makeKeyAndOrderFront(nil)

        NSAnimationContext.runAnimationGroup { context in
            context.duration = config.fadeInDuration
            panel.animator().alphaValue = 1.0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + config.displayDuration) { [weak self, config] in
            self?.dismissToast(fadeOutDuration: config.fadeOutDuration)
        }
    }

    private func playSound(path: String) {
        let fileURL: URL

        if path.hasPrefix("/") {
            fileURL = URL(fileURLWithPath: path)
        } else {
            var soundName = path
            var fileExtension = "wav"

            if let lastDot = soundName.lastIndex(of: ".") {
                fileExtension = String(soundName[soundName.index(after: lastDot)...])
                soundName = String(soundName[..<lastDot])
            }

            guard let bundlePath = Bundle.main.path(forResource: soundName, ofType: fileExtension) else {
                NSLog("Sound file not found in bundle: \(soundName).\(fileExtension)")
                return
            }
            fileURL = URL(fileURLWithPath: bundlePath)
        }

        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            NSLog("Sound file not found: \(fileURL.path)")
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: fileURL)
            audioPlayer?.play()
        } catch {
            NSLog("Error playing sound: \(error.localizedDescription)")
        }
    }

    private func dismissToast(fadeOutDuration: TimeInterval) {
        guard let panel = self.window else {
            NSApp.terminate(nil)
            return
        }

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = fadeOutDuration
            panel.animator().alphaValue = 0.0
        }, completionHandler: {
            panel.orderOut(nil)
            NSApp.terminate(nil)
        })
    }
}
