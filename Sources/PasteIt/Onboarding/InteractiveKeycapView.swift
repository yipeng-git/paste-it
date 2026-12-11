import PasteItCore
import SwiftUI

/// Visual scale preset for tactile keycaps across Onboarding and Settings.
enum KeycapSize {
    case regular
    case compact

    var cornerRadius: CGFloat {
        switch self {
        case .regular: return 9
        case .compact: return 6.5
        }
    }

    var lipOffset: CGFloat {
        switch self {
        case .regular: return 2.5
        case .compact: return 1.8
        }
    }

    func fontSize(isModifier: Bool) -> CGFloat {
        switch self {
        case .regular: return isModifier ? 16 : 15
        case .compact: return isModifier ? 12.5 : 12
        }
    }

    func width(for token: InteractiveKeyToken, minWidth: CGFloat) -> CGFloat {
        switch self {
        case .regular:
            switch token {
            case .space: return max(minWidth, 74)
            case .returnKey: return max(minWidth, 58)
            case .shift, .command: return max(minWidth, 46)
            default: return minWidth
            }
        case .compact:
            switch token {
            case .space: return max(minWidth, 52)
            case .returnKey: return max(minWidth, 34)
            case .shift, .command: return max(minWidth, 27)
            default: return minWidth
            }
        }
    }
}

/// Tactile macOS keycap that animates smoothly between idle, pressed, and completed states.
struct InteractiveKeycapView: View {
    let token: InteractiveKeyToken
    let state: KeycapVisualState
    var minWidth: CGFloat = 44
    var height: CGFloat = 40
    var size: KeycapSize = .regular

    private var isPressed: Bool { state == .pressed }
    private var isCompleted: Bool { state == .completed }

    var body: some View {
        let radius = size.cornerRadius
        let lip = size.lipOffset
        let width = size.width(for: token, minWidth: minWidth)

        ZStack {
            // Bottom keycap lip (collapses when pressed down).
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(lipColor)
                .offset(y: isPressed ? 0 : lip)

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(fillColor)
                .overlay {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .stroke(borderColor, lineWidth: isPressed || isCompleted ? 1.5 : 1)
                }
                .overlay {
                    Text(token.symbol)
                        .font(.system(size: size.fontSize(isModifier: token.isModifier), weight: .semibold, design: .rounded))
                        .foregroundStyle(labelColor)
                }
                .offset(y: isPressed ? lip : 0)
        }
        .frame(minWidth: width, maxWidth: width, minHeight: height, maxHeight: height)
        .scaleEffect(isCompleted ? 1.05 : 1.0)
        .animation(.spring(response: 0.16, dampingFraction: 0.72), value: state)
    }

    private var fillColor: Color {
        switch state {
        case .idle:
            return Color(nsColor: .controlBackgroundColor)
        case .pressed:
            return Color.accentColor.opacity(0.22)
        case .completed:
            return Color.green.opacity(0.20)
        }
    }

    private var borderColor: Color {
        switch state {
        case .idle:
            return Color.primary.opacity(0.20)
        case .pressed:
            return Color.accentColor
        case .completed:
            return Color.green.opacity(0.85)
        }
    }

    private var lipColor: Color {
        switch state {
        case .idle:
            return Color.primary.opacity(0.16)
        case .pressed:
            return Color.clear
        case .completed:
            return Color.green.opacity(0.35)
        }
    }

    private var labelColor: Color {
        switch state {
        case .idle:
            return .primary
        case .pressed:
            return Color.accentColor
        case .completed:
            return .green
        }
    }
}

/// Horizontal group of live keycaps connected with `+` separators.
struct InteractiveKeyChordView: View {
    let tokens: [InteractiveKeyToken]
    let state: OnboardingInteractiveState
    var minWidth: CGFloat = 44
    var height: CGFloat = 40

    var body: some View {
        HStack(spacing: 7) {
            ForEach(Array(tokens.enumerated()), id: \.offset) { index, token in
                if index > 0 {
                    Text("+")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                InteractiveKeycapView(
                    token: token,
                    state: state.visualState(for: token),
                    minWidth: minWidth,
                    height: height
                )
            }
        }
    }
}

/// Compact tactile keycap chord for Settings rows with live keyboard linkage and click feedback.
struct CompactKeyChordView: View {
    let tokens: [InteractiveKeyToken]
    let accessibilitySummary: String

    @ObservedObject private var monitor = SettingsKeycapMonitor.shared
    @State private var isMousePressed = false

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Array(tokens.enumerated()), id: \.offset) { _, token in
                InteractiveKeycapView(
                    token: token,
                    state: monitor.visualState(
                        for: token,
                        in: tokens,
                        isMousePressed: isMousePressed
                    ),
                    minWidth: 25,
                    height: 23,
                    size: .compact
                )
            }
        }
        .padding(.bottom, 2)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isMousePressed { isMousePressed = true }
                }
                .onEnded { _ in
                    isMousePressed = false
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }
}
