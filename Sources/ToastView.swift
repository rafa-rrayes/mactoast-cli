import SwiftUI
import AppKit

struct ToastView: View {
    let message: String
    let title: String?
    let fontSize: CGFloat
    let backgroundColor: NSColor
    let textColor: NSColor
    let cornerRadius: CGFloat
    let width: CGFloat
    let height: CGFloat
    let icon: String?
    let clickToDismiss: Bool
    var onTap: (() -> Void)?

    var body: some View {
        ZStack {
            VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))

            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Color(nsColor: backgroundColor))

            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)

            if let title = title {
                HStack(alignment: .top, spacing: 12) {
                    if let iconName = icon, !iconName.isEmpty {
                        Image(systemName: iconName)
                            .font(.system(size: fontSize + 4, weight: .semibold))
                            .foregroundStyle(Color(nsColor: textColor))
                            .padding(.top, 2)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.system(size: fontSize + 2, weight: .bold))
                            .foregroundStyle(Color(nsColor: textColor))

                        Text(message)
                            .font(.system(size: fontSize, weight: .regular))
                            .foregroundStyle(Color(nsColor: textColor).opacity(0.85))
                            .lineLimit(nil)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            } else {
                HStack(spacing: 12) {
                    if let iconName = icon, !iconName.isEmpty {
                        Image(systemName: iconName)
                            .font(.system(size: fontSize + 4, weight: .semibold))
                            .foregroundStyle(Color(nsColor: textColor))
                    }

                    Text(message)
                        .font(.system(size: fontSize, weight: .medium))
                        .foregroundStyle(Color(nsColor: textColor))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
        }
        .frame(width: width, height: height)
        .contentShape(Rectangle())
        .onTapGesture {
            if clickToDismiss {
                onTap?()
            }
        }
    }
}
