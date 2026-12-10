import PasteItCore
import SwiftUI

/// Tactile macOS keycap that animates smoothly between idle, pressed, and completed states.
struct InteractiveKeycapView: View {
    let token: InteractiveKeyToken
    let state: KeycapVisualState
    var minWidth: CGFloat = 44
    var height: CGFloat = 40

    private var isPressed: Bool { state == .pressed }
    private var isCompleted: Bool { state == .completed }

    var body: some View {
        ZStack {
            // Bottom keycap lip (collapses when pressed down).
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(lipColor)
                .offset(y: isPressed ? 0 : 2.5)

            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(fillColor)
                .overlay {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .stroke(borderColor, lineWidth: isPressed || isCompleted ? 1.5 : 1)
                }
                .overlay {
                    Text(token.symbol)
                        .font(.system(size: token.isModifier ? 16 : 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(labelColor)
                }
                .offset(y: isPressed ? 2.5 : 0)
        }
        .frame(minWidth: widthForToken, maxWidth: widthForToken, minHeight: height, maxHeight: height)
        .scaleEffect(isCompleted ? 1.05 : 1.0)
        .animation(.spring(response: 0.16, dampingFraction: 0.72), value: state)
    }

    private var widthForToken: CGFloat {
        switch token {
        case .returnKey: return max(minWidth, 58)
        case .shift, .command: return max(minWidth, 46)
        default: return minWidth
        }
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
