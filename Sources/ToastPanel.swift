import Cocoa

class ToastPanel: NSPanel {

    init(contentRect: NSRect, contentViewController: NSViewController, clickToDismiss: Bool = true) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        self.contentViewController = contentViewController

        isOpaque = false
        backgroundColor = .clear
        hasShadow = true

        level = .screenSaver
        collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary
        ]

        hidesOnDeactivate = false
        ignoresMouseEvents = !clickToDismiss
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}
