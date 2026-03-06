import AppKit

let mactoastVersion = "1.0.0"

enum ToastPosition: String {
    case topRight = "top-right"
    case topLeft = "top-left"
    case bottomRight = "bottom-right"
    case bottomLeft = "bottom-left"
    case center = "center"

    static let `default` = ToastPosition.bottomRight
}

enum ToastStylePreset: String {
    case success, error, warning, info

    var backgroundColor: NSColor {
        switch self {
        case .success: return NSColor(calibratedRed: 0.2, green: 0.8, blue: 0.3, alpha: 0.85)
        case .error:   return NSColor(calibratedRed: 0.9, green: 0.2, blue: 0.2, alpha: 0.85)
        case .warning: return NSColor(calibratedRed: 1.0, green: 0.6, blue: 0.0, alpha: 0.85)
        case .info:    return NSColor(calibratedRed: 0.2, green: 0.5, blue: 0.9, alpha: 0.85)
        }
    }

    var textColor: NSColor {
        switch self {
        case .success, .warning: return .black
        case .error, .info:      return .white
        }
    }

    var icon: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .error:   return "xmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .info:    return "info.circle.fill"
        }
    }

    var sound: String {
        switch self {
        case .success: return "confirmation1"
        case .error:   return "beep1"
        case .warning: return "beep1"
        case .info:    return "confirmation2"
        }
    }
}

enum ConfigAction {
    case showToast(ToastConfig)
    case printHelp
    case printVersion
}

struct ToastConfig {
    var message: String
    var title: String?

    var width: CGFloat?
    var height: CGFloat?
    var minWidth: CGFloat = 100
    var maxWidth: CGFloat = 400
    var position: ToastPosition = .default
    var fontSize: CGFloat = 14
    var backgroundColor: NSColor = NSColor(calibratedWhite: 0.1, alpha: 0.85)
    var textColor: NSColor = .white
    var cornerRadius: CGFloat = 16
    var displayDuration: TimeInterval = 2.5
    var fadeOutDuration: TimeInterval = 0.2
    var fadeInDuration: TimeInterval = 0.2
    var x: CGFloat?
    var y: CGFloat?
    var windowLevel: String?
    var icon: String?
    var clickToDismiss: Bool = true
    var sound: String?
}

extension ToastConfig {
    static func fromCommandLine() -> ConfigAction {
        var config = ToastConfig(message: "")
        let args = Array(CommandLine.arguments.dropFirst())

        var i = 0
        var messageParts: [String] = []

        func readValue(after index: inout Int) -> String? {
            guard index + 1 < args.count else { return nil }
            index += 1
            return args[index]
        }

        while i < args.count {
            let arg = args[i]

            if arg == "--help" || arg == "-h" {
                return .printHelp
            } else if arg == "--version" || arg == "-v" {
                return .printVersion
            } else if arg == "--style", let value = readValue(after: &i) {
                if let preset = ToastStylePreset(rawValue: value.lowercased()) {
                    config.backgroundColor = preset.backgroundColor
                    config.textColor = preset.textColor
                    config.icon = preset.icon
                    config.sound = preset.sound
                }
            } else if arg == "--title", let value = readValue(after: &i) {
                config.title = value
            } else if arg == "--width", let value = readValue(after: &i), let w = Double(value) {
                config.width = max(50, CGFloat(w))
            } else if arg == "--height", let value = readValue(after: &i), let h = Double(value) {
                config.height = max(30, CGFloat(h))
            } else if arg == "--min-width", let value = readValue(after: &i), let w = Double(value) {
                config.minWidth = max(50, CGFloat(w))
            } else if arg == "--max-width", let value = readValue(after: &i), let w = Double(value) {
                config.maxWidth = max(50, CGFloat(w))
            } else if arg == "--font-size", let value = readValue(after: &i), let fs = Double(value) {
                config.fontSize = max(8, CGFloat(fs))
            } else if arg == "--bg", let value = readValue(after: &i) {
                if let color = NSColor.fromHexString(value) {
                    config.backgroundColor = color
                }
            } else if arg == "--position", let value = readValue(after: &i) {
                if let pos = ToastPosition(rawValue: value.lowercased()) {
                    config.position = pos
                }
            } else if arg == "--text-color", let value = readValue(after: &i) {
                if let color = NSColor.fromHexString(value) {
                    config.textColor = color
                }
            } else if arg == "--corner-radius", let value = readValue(after: &i), let cr = Double(value) {
                config.cornerRadius = max(0, CGFloat(cr))
            } else if arg == "--display-duration", let value = readValue(after: &i), let dur = Double(value) {
                config.displayDuration = max(0.1, dur)
            } else if arg == "--fade-out-duration", let value = readValue(after: &i), let dur = Double(value) {
                config.fadeOutDuration = max(0.0, dur)
            } else if arg == "--fade-in-duration", let value = readValue(after: &i), let dur = Double(value) {
                config.fadeInDuration = max(0.0, dur)
            } else if arg == "--x", let value = readValue(after: &i), let xVal = Double(value) {
                config.x = CGFloat(xVal)
            } else if arg == "--y", let value = readValue(after: &i), let yVal = Double(value) {
                config.y = CGFloat(yVal)
            } else if arg == "--window-level", let value = readValue(after: &i) {
                config.windowLevel = value
            } else if arg == "--icon", let value = readValue(after: &i) {
                config.icon = value
            } else if arg == "--click-to-dismiss", let value = readValue(after: &i) {
                config.clickToDismiss = value.lowercased() == "true" || value == "1"
            } else if arg == "--no-click-to-dismiss" {
                config.clickToDismiss = false
            } else if arg == "--sound", let value = readValue(after: &i) {
                config.sound = value
            } else if arg.hasPrefix("--") {
                if i + 1 < args.count && !args[i + 1].hasPrefix("--") {
                    i += 1
                }
            } else {
                messageParts.append(arg)
            }

            i += 1
        }

        if !messageParts.isEmpty {
            config.message = messageParts.joined(separator: " ")
        }

        // Stdin support: if no message and stdin is a pipe, read from it
        if config.message.isEmpty && isatty(fileno(stdin)) == 0 {
            let stdinData = FileHandle.standardInput.availableData
            if let stdinStr = String(data: stdinData, encoding: .utf8) {
                config.message = stdinStr.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }

        // No message at all -> show help
        if config.message.isEmpty {
            return .printHelp
        }

        return .showToast(config)
    }

    static func printHelp() {
        let help = """
        mactoast \(mactoastVersion) - Beautiful toast notifications for macOS

        USAGE:
            mactoast <message> [options]
            echo "message" | mactoast [options]

        ARGUMENTS:
            <message>                   The notification text to display

        OPTIONS:
            --style <name>              Apply a preset style (success, error, warning, info)
            --title <text>              Bold title line above the message
            --icon <name>               SF Symbol name (e.g., checkmark.circle.fill)
            --sound <name>              Sound to play (e.g., beep1, confirmation1, or file path)

            --bg <hex>                  Background color (#RRGGBB or #RRGGBBAA)
            --text-color <hex>          Text color (#RRGGBB)
            --font-size <pt>            Font size in points (default: 14)
            --corner-radius <pt>        Corner radius (default: 16)

            --width <pt>                Fixed width (disables auto-sizing)
            --height <pt>               Fixed height (disables auto-sizing)
            --min-width <pt>            Minimum auto-size width (default: 100)
            --max-width <pt>            Maximum auto-size width (default: 400)

            --position <pos>            Position: top-right, top-left, bottom-right,
                                        bottom-left, center (default: bottom-right)
            --x <pt>                    Exact X coordinate (overrides position)
            --y <pt>                    Exact Y coordinate (overrides position)
            --window-level <level>      Window level: normal, floating, status, modal, max

            --display-duration <sec>    How long to show (default: 2.5)
            --fade-in-duration <sec>    Fade in time (default: 0.2)
            --fade-out-duration <sec>   Fade out time (default: 0.2)

            --no-click-to-dismiss       Disable click-to-dismiss

            -h, --help                  Show this help message
            -v, --version               Show version

        EXAMPLES:
            mactoast "Hello World"
            mactoast "Build passed" --style success
            mactoast "Deploy failed" --style error --title "CI/CD"
            echo "Piped message" | mactoast --style info
            mactoast "Custom" --bg "#FF6B35" --icon flame.fill --width 300

        STYLES:
            success     Green background, checkmark icon, confirmation sound
            error       Red background, X mark icon, beep sound
            warning     Orange background, warning icon, beep sound
            info        Blue background, info icon, confirmation sound
        """
        print(help)
    }
}

extension NSColor {
    static func fromHexString(_ hex: String) -> NSColor? {
        var string = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if string.hasPrefix("#") {
            string.removeFirst()
        }

        guard string.count == 6 || string.count == 8,
              let value = UInt64(string, radix: 16) else {
            return nil
        }

        let r, g, b, a: CGFloat

        if string.count == 6 {
            r = CGFloat((value & 0xFF0000) >> 16) / 255.0
            g = CGFloat((value & 0x00FF00) >> 8) / 255.0
            b = CGFloat(value & 0x0000FF) / 255.0
            a = 0.85
        } else {
            r = CGFloat((value & 0xFF000000) >> 24) / 255.0
            g = CGFloat((value & 0x00FF0000) >> 16) / 255.0
            b = CGFloat((value & 0x0000FF00) >> 8) / 255.0
            a = CGFloat(value & 0x000000FF) / 255.0
        }

        return NSColor(calibratedRed: r, green: g, blue: b, alpha: a)
    }
}
