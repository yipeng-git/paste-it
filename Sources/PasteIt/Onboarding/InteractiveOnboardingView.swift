import AppKit
import PasteItCore
import SwiftUI

/// Horizontal numbered circle stepper (`① Copy ──▶ ② Open ──▶ ③ Paste`) tailored for macOS onboarding.
private struct OnboardingNumberedStepperView: View {
    let currentStep: Int
    let isAllCompleted: Bool
    let titles: [String]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Array(titles.enumerated()), id: \.offset) { index, title in
                let number = index + 1
                let isDone = isAllCompleted || number < currentStep
                let isCurrent = !isAllCompleted && number == currentStep

                stepNode(
                    number: number,
                    title: title,
                    isDone: isDone,
                    isCurrent: isCurrent
                )

                if index < titles.count - 1 {
                    stepConnector(isCompleted: isAllCompleted || number < currentStep)
                }
            }
        }
        .frame(height: 34)
        .animation(.spring(response: 0.28, dampingFraction: 0.82), value: currentStep)
        .animation(.spring(response: 0.28, dampingFraction: 0.82), value: isAllCompleted)
    }

    private func stepNode(
        number: Int,
        title: String,
        isDone: Bool,
        isCurrent: Bool
    ) -> some View {
        HStack(spacing: 7) {
            ZStack {
                if isCurrent {
                    Circle()
                        .fill(Color.accentColor.opacity(0.18))
                        .frame(width: 28, height: 28)
                }

                Circle()
                    .fill(circleFill(isDone: isDone, isCurrent: isCurrent))
                    .frame(width: 22, height: 22)
                    .overlay {
                        if !isDone && !isCurrent {
                            Circle()
                                .stroke(Color.primary.opacity(0.20), lineWidth: 1)
                        }
                    }

                if isDone {
                    Image(systemName: "checkmark")
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundStyle(.white)
                } else {
                    Text("\(number)")
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .foregroundStyle(isCurrent ? Color.white : Color.secondary)
                }
            }
            .frame(width: 28, height: 28)

            Text(title)
                .font(.system(size: 12.5, weight: isCurrent ? .semibold : .medium))
                .foregroundStyle(labelColor(isDone: isDone, isCurrent: isCurrent))
                .lineLimit(1)
        }
        .padding(.leading, 4)
        .padding(.trailing, 10)
        .padding(.vertical, 3)
        .background {
            if isCurrent {
                Capsule()
                    .fill(Color.accentColor.opacity(0.10))
                    .overlay {
                        Capsule()
                            .stroke(Color.accentColor.opacity(0.25), lineWidth: 1)
                    }
            }
        }
    }

    private func stepConnector(isCompleted: Bool) -> some View {
        HStack(spacing: 3) {
            Capsule()
                .fill(isCompleted ? Color.accentColor.opacity(0.75) : Color.primary.opacity(0.14))
                .frame(width: 26, height: 1.5)
            Image(systemName: "chevron.right")
                .font(.system(size: 8.5, weight: .bold))
                .foregroundStyle(isCompleted ? Color.accentColor.opacity(0.85) : Color.primary.opacity(0.22))
        }
    }

    private func circleFill(isDone: Bool, isCurrent: Bool) -> Color {
        if isDone {
            return isAllCompleted ? .green : Color.accentColor
        }
        if isCurrent {
            return Color.accentColor
        }
        return Color.primary.opacity(0.05)
    }

    private func labelColor(isDone: Bool, isCurrent: Bool) -> Color {
        if isCurrent {
            return .primary
        }
        if isDone {
            return .primary.opacity(0.82)
        }
        return .secondary.opacity(0.75)
    }
}

/// Native-feeling blinking text caret inside the persistent practice input box.
private struct BlinkingCaretView: View {
    @State private var visible = true

    var body: some View {
        RoundedRectangle(cornerRadius: 1)
            .fill(Color.accentColor)
            .frame(width: 1.8, height: 16)
            .opacity(visible ? 1 : 0.12)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.52).repeatForever(autoreverses: true)) {
                    visible = false
                }
            }
    }
}

/// 3-step interactive keyboard-driven onboarding view for first-launch / Tutorial.
struct InteractiveOnboardingView: View {
    @ObservedObject var controller: OnboardingInteractiveController

    @FocusState private var isManualPasteFieldFocused: Bool
    @State private var isHoveringInputBox = false

    static let windowWidth: CGFloat = 620
    static let windowHeight: CGFloat = 424

    private var state: OnboardingInteractiveState { controller.state }

    /// Phases that share the persistent top Practice Input Box without remounting or shifting it.
    private var usesPersistentInputWorkspace: Bool {
        state.phase != .copySample
    }

    private var stepperTitles: [String] {
        [
            L10n.tr("onboarding.v2.step.copy", default: "Copy"),
            L10n.tr("onboarding.v2.step.open", default: "Open Panel"),
            L10n.tr("onboarding.v2.step.paste", default: "Paste")
        ]
    }

    var body: some View {
        VStack(spacing: 0) {
            headerBar
                .padding(.horizontal, 24)
                .padding(.top, 14)
                .padding(.bottom, 10)

            stageCard
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            footerBar
                .padding(.horizontal, 24)
                .padding(.top, 10)
                .padding(.bottom, 14)
        }
        .frame(width: Self.windowWidth, height: Self.windowHeight)
        .background(Color(nsColor: .windowBackgroundColor))
        .onAppear {
            controller.start()
        }
        .onDisappear {
            if isHoveringInputBox {
                isHoveringInputBox = false
                NSCursor.arrow.set()
            }
            controller.stop()
        }
        .onChange(of: state.phase) { _, newPhase in
            if newPhase == .manualPasteFallback {
                DispatchQueue.main.async {
                    isManualPasteFieldFocused = true
                }
            } else {
                isManualPasteFieldFocused = false
            }
        }
    }

    // MARK: - Header (Fixed Geometry so Stage Card Never Shifts Vertically)

    private var headerBar: some View {
        VStack(spacing: 8) {
            OnboardingNumberedStepperView(
                currentStep: state.phase.stepNumber,
                isAllCompleted: state.phase == .completed,
                titles: stepperTitles
            )

            // Fixed-height title + subtitle container prevents 1-line vs 2-line wraps from shifting the card below.
            VStack(spacing: 3) {
                Text(headerTitle)
                    .font(.system(size: 16.5, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                Text(headerSubtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50, alignment: .top)
        }
    }

    private var headerTitle: String {
        switch state.phase {
        case .copySample:
            return L10n.tr("onboarding.v2.copy.title", default: "Copy this snippet to save it")
        case .focusAndOpen:
            return state.isInputFocused
                ? L10n.tr("onboarding.v2.open.title", default: "Now open your clipboard timeline")
                : L10n.tr("onboarding.v2.focus.title", default: "Click the input box below to place your cursor")
        case .pickAndPaste:
            return L10n.tr("onboarding.v2.pick.title", default: "Paste the clip into the input box")
        case .grantAccessibility:
            return L10n.tr("onboarding.v2.ax.title", default: "Enable one-step paste")
        case .manualPasteFallback:
            return L10n.tr("onboarding.v2.manual.title", default: "Paste into the box")
        case .completed:
            return L10n.tr("onboarding.v2.done.title", default: "You're all set!")
        }
    }

    private var headerSubtitle: String {
        switch state.phase {
        case .copySample:
            return L10n.tr(
                "onboarding.v2.copy.subtitle",
                default: "Press ⌘C now — watch the keys light up and ⌘C flash in your menu bar."
            )
        case .focusAndOpen:
            return state.isInputFocused
                ? L10n.tr(
                    "onboarding.v2.open.subtitleDynamic",
                    default: "Your cursor is blinking inside the input box. Press %@ to pop up Paste It.",
                    controller.showTimelineShortcutDisplay
                )
                : L10n.tr(
                    "onboarding.v2.focus.subtitle",
                    default: "Just like pasting in Notes or Messages: click where you want the text to go first."
                )
        case .pickAndPaste:
            return L10n.tr(
                "onboarding.v2.pick.subtitle",
                default: "Double-click the sample card below or press Return to paste it straight into the box."
            )
        case .grantAccessibility:
            return L10n.tr(
                "onboarding.v2.ax.subtitle",
                default: "Allow Accessibility once so Paste It can paste directly into any Mac app."
            )
        case .manualPasteFallback:
            return L10n.tr(
                "onboarding.v2.manual.subtitle",
                default: "Clip copied! Press ⌘V inside the input box to finish."
            )
        case .completed:
            return L10n.tr(
                "onboarding.v2.done.subtitleDynamic",
                default: "Copied, opened with %@, and pasted. Paste It runs quietly in your menu bar.",
                controller.showTimelineShortcutDisplay
            )
        }
    }

    // MARK: - Stage Card

    private var stageCard: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(nsColor: .controlBackgroundColor))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                }

            if usesPersistentInputWorkspace {
                persistentWorkspaceStage
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
            } else {
                copySampleStage
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            }
        }
    }

    // MARK: - Persistent Workspace (Step 2 → Step 3 → Completion)
    // Keeping `persistentPracticeInputBox` outside the phase `switch` preserves its SwiftUI identity
    // and locks its exact top Y coordinate across Step 2, Step 3, Accessibility grant, and Completion.

    private var persistentWorkspaceStage: some View {
        VStack(spacing: 12) {
            persistentPracticeInputBox

            ZStack {
                switch state.phase {
                case .focusAndOpen:
                    focusAndOpenControls
                case .pickAndPaste:
                    pickAndPasteControls
                case .grantAccessibility:
                    grantAccessibilityControls
                case .manualPasteFallback:
                    manualPasteFallbackControls
                case .completed:
                    completedControls
                case .copySample:
                    EmptyView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .animation(.easeInOut(duration: 0.18), value: state.phase)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var persistentPracticeInputBox: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Label(
                    L10n.tr("onboarding.v2.input.label", default: "Practice Input"),
                    systemImage: "text.cursor"
                )
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)

                Spacer()

                inputStatusBadge
            }
            .frame(height: 18)

            // Single permanent input box container — never unmounted across Steps 2 & 3!
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(Color(nsColor: .textBackgroundColor))

                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(inputBorderColor, lineWidth: inputBorderWidth)

                if state.phase == .manualPasteFallback {
                    TextField(
                        L10n.tr("onboarding.v2.manual.placeholder", default: "Click here and press ⌘V to paste…"),
                        text: Binding(
                            get: { controller.manualPasteDraft },
                            set: { newValue in
                                controller.manualPasteDraft = newValue
                                controller.handleManualPasteInputChanged(newValue)
                            }
                        )
                    )
                    .textFieldStyle(.plain)
                    .font(.system(size: 13.5))
                    .focused($isManualPasteFieldFocused)
                    .padding(.horizontal, 12)
                } else {
                    HStack(spacing: 2) {
                        if showsBlinkingCaret {
                            BlinkingCaretView()
                        }

                        if state.phase == .completed {
                            Text(state.pastedText ?? controller.sampleText)
                                .font(.system(size: 13.5, weight: .medium))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                        } else {
                            Text(inputPlaceholderText)
                                .font(.system(size: 13.5))
                                .foregroundStyle(.tertiary)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 12)
                }
            }
            .frame(height: 40)
            .frame(maxWidth: .infinity)
            .shadow(
                color: (state.phase == .focusAndOpen && state.isInputFocused)
                    ? Color.accentColor.opacity(0.16)
                    : .clear,
                radius: 4
            )
            .contentShape(Rectangle())
            .onTapGesture {
                if state.phase == .focusAndOpen && !state.isInputFocused {
                    controller.markPracticeBoxFocused()
                }
            }
            .onHover { hovering in
                let shouldShowIBeam = hovering && state.phase != .completed
                if shouldShowIBeam && !isHoveringInputBox {
                    isHoveringInputBox = true
                    NSCursor.iBeam.set()
                } else if !shouldShowIBeam && isHoveringInputBox {
                    isHoveringInputBox = false
                    NSCursor.arrow.set()
                }
            }
        }
    }

    private var showsBlinkingCaret: Bool {
        switch state.phase {
        case .focusAndOpen:
            return state.isInputFocused
        case .pickAndPaste, .grantAccessibility:
            return true
        case .copySample, .manualPasteFallback, .completed:
            return false
        }
    }

    private var inputPlaceholderText: String {
        if state.phase == .focusAndOpen && !state.isInputFocused {
            return L10n.tr(
                "onboarding.v2.focus.placeholderTap",
                default: "Click here to place your cursor…"
            )
        }
        return L10n.tr(
            "onboarding.v2.focus.placeholderReady",
            default: "Pasted text will appear right here…"
        )
    }

    private var inputBorderColor: Color {
        switch state.phase {
        case .completed:
            return Color.green.opacity(0.80)
        case .focusAndOpen:
            return state.isInputFocused ? Color.accentColor : Color.accentColor.opacity(0.75)
        case .pickAndPaste, .grantAccessibility, .manualPasteFallback:
            return Color.accentColor.opacity(0.80)
        case .copySample:
            return Color.primary.opacity(0.15)
        }
    }

    private var inputBorderWidth: CGFloat {
        switch state.phase {
        case .focusAndOpen where state.isInputFocused, .manualPasteFallback:
            return 2.0
        case .completed:
            return 1.75
        default:
            return 1.5
        }
    }

    @ViewBuilder
    private var inputStatusBadge: some View {
        switch state.phase {
        case .focusAndOpen:
            if state.isInputFocused {
                Label(
                    L10n.tr("onboarding.v2.focus.cursorReadyTag", default: "Cursor active"),
                    systemImage: "checkmark.circle.fill"
                )
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Color.accentColor)
            } else {
                Text(L10n.tr("onboarding.v2.focus.clickTag", default: "Step 1: Click input"))
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.accentColor.opacity(0.12), in: Capsule())
            }
        case .pickAndPaste, .grantAccessibility:
            Text(L10n.tr("onboarding.v2.pick.targetTag", default: "Waiting for paste…"))
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
        case .manualPasteFallback:
            Text(L10n.tr("onboarding.v2.manual.targetTag", default: "Press ⌘V here"))
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.accentColor)
        case .completed:
            Label(
                L10n.tr("onboarding.v2.done.pastedTag", default: "Pasted!"),
                systemImage: "checkmark.circle.fill"
            )
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.green)
        case .copySample:
            EmptyView()
        }
    }

    // MARK: - Step 1 Content

    private var copySampleStage: some View {
        VStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label(L10n.tr("onboarding.v2.copy.badge", default: "Sample clip"), systemImage: "doc.on.clipboard")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                    Spacer()
                    if !state.completedChord.isEmpty {
                        Label(L10n.tr("onboarding.v2.copy.captured", default: "Saved!"), systemImage: "checkmark.circle.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.green)
                    }
                }
                Text(controller.sampleText)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(nsColor: .windowBackgroundColor))
            )
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(
                        state.completedChord.isEmpty ? Color.accentColor.opacity(0.65) : Color.green.opacity(0.8),
                        lineWidth: 1.5
                    )
            }

            HStack(spacing: 14) {
                InteractiveKeyChordView(tokens: [.command, .c], state: state)

                Text(L10n.tr("onboarding.v2.or", default: "or"))
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)

                Button(L10n.tr("onboarding.v2.copy.button", default: "Copy Sample")) {
                    controller.copySampleWithButton()
                }
                .buttonStyle(.bordered)
            }
        }
    }

    // MARK: - Step 2 Action Slot (Below Persistent Input Box)

    private var focusAndOpenControls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                if state.isInputFocused {
                    Image(systemName: "arrow.turn.down.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.accentColor)
                }
                Text(
                    state.isInputFocused
                        ? (controller.isDefaultShowTimelineShortcut
                            ? L10n.tr(
                                "onboarding.v2.open.inlinePrompt",
                                default: "Now hold ⇧ + ⌘ and press V to open Paste It:"
                            )
                            : L10n.tr(
                                "onboarding.v2.open.inlinePromptDynamic",
                                default: "Now press %@ to open Paste It:",
                                controller.showTimelineShortcutDisplay
                            ))
                        : L10n.tr(
                            "onboarding.v2.focus.inlineBeforeFocusDynamic",
                            default: "After clicking the input box above, press %@:",
                            controller.showTimelineShortcutDisplay
                        )
                )
                .font(.system(size: 12.5, weight: state.isInputFocused ? .semibold : .regular))
                .foregroundStyle(state.isInputFocused ? .primary : .secondary)
            }

            HStack(spacing: 14) {
                if controller.isDefaultShowTimelineShortcut {
                    InteractiveKeyChordView(
                        tokens: [.shift, .command, .v],
                        state: state,
                        minWidth: 46,
                        height: 42
                    )
                    .opacity(state.isInputFocused ? 1 : 0.42)
                } else {
                    ShortcutKeyChordDisplay(
                        binding: controller.showTimelineShortcutBinding
                    )
                    .scaleEffect(1.25)
                    .padding(.horizontal, 12)
                    .opacity(state.isInputFocused ? 1 : 0.42)
                }

                if controller.showHotkeyFallbackHint {
                    Button(L10n.tr("onboarding.v2.open.fallback", default: "Open Timeline")) {
                        controller.openTimelineWithButton()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
            }

            if controller.showHotkeyFallbackHint && state.hotkeyRegistrationFailed {
                Text(
                    L10n.tr(
                        "onboarding.v2.open.conflictDynamic",
                        default: "%@ may be used by another app.",
                        controller.showTimelineShortcutDisplay
                    )
                )
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            }
        }
        .animation(.easeInOut(duration: 0.18), value: state.isInputFocused)
    }

    // MARK: - Step 3a Action Slot (Picking Card in Real Timeline)

    private var pickAndPasteControls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.accentColor)
                Text(
                    L10n.tr(
                        "onboarding.v2.pick.inlinePrompt",
                        default: "In the timeline below, press Return or double-click the card:"
                    )
                )
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundStyle(.primary)
            }

            InteractiveKeyChordView(tokens: [.returnKey], state: state, minWidth: 64, height: 40)

            Text(
                L10n.tr(
                    "onboarding.v2.pick.alt",
                    default: "Press Return, press ⌘1, or double-click the card below"
                )
            )
            .font(.system(size: 11.5))
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Step 3b Action Slot (Just-in-Time Accessibility Prompt)

    private var grantAccessibilityControls: some View {
        VStack(spacing: 9) {
            VStack(alignment: .leading, spacing: 5) {
                Label(
                    L10n.tr(
                        "onboarding.v2.ax.step1",
                        default: "1. Click “Grant Accessibility…” below (if macOS asks, choose Open System Settings)."
                    ),
                    systemImage: "1.circle.fill"
                )
                Label(
                    L10n.tr(
                        "onboarding.v2.ax.step2",
                        default: "2. Turn ON Paste It under Privacy & Security → Accessibility — we’ll return and paste automatically."
                    ),
                    systemImage: "2.circle.fill"
                )
            }
            .font(.system(size: 11.5))
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(nsColor: .windowBackgroundColor))
            )

            HStack(spacing: 10) {
                Button(L10n.tr("onboarding.v2.ax.grantButton", default: "Grant Accessibility…")) {
                    controller.openAccessibilitySettings()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.regular)

                Button(L10n.tr("onboarding.v2.ax.skipButton", default: "Use Copy Only instead")) {
                    controller.skipAccessibilityToCopyOnly()
                }
                .buttonStyle(.plain)
                .font(.system(size: 11.5))
                .foregroundStyle(.secondary)

                Spacer(minLength: 4)

                HStack(spacing: 5) {
                    ProgressView()
                        .controlSize(.small)
                    Text(L10n.tr("onboarding.v2.pick.targetTag", default: "Waiting for paste…"))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: - Step 3c Action Slot (Copy Only Manual ⌘V Fallback)

    private var manualPasteFallbackControls: some View {
        VStack(spacing: 10) {
            InteractiveKeyChordView(tokens: [.command, .v], state: state)
        }
    }

    // MARK: - Step 3d Action Slot (Inline Completion + Power Features Lab Invitation)

    private var completedControls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Label(
                    state.isAccessibilityTrusted
                        ? L10n.tr("onboarding.v2.done.modeDirect", default: "Direct Paste enabled — one-step paste ready")
                        : L10n.tr("onboarding.v2.done.modeCopyOnly", default: "Copy Only mode — enable Direct Paste anytime in Settings"),
                    systemImage: state.isAccessibilityTrusted ? "bolt.fill" : "doc.on.clipboard"
                )
                .font(.system(size: 11.5))
                .foregroundStyle(.secondary)
                .lineLimit(1)

                Spacer(minLength: 8)

                Toggle(
                    L10n.tr("settings.launchAtLogin", default: "Launch at login"),
                    isOn: Binding(
                        get: { controller.launchAtLogin },
                        set: { controller.setLaunchAtLogin($0) }
                    )
                )
                .toggleStyle(.checkbox)
                .disabled(!LaunchAtLoginManager.supportsLaunchAtLogin)
                .font(.system(size: 12))
                .fixedSize(horizontal: true, vertical: false)
            }
            .padding(.horizontal, 2)

            Button {
                controller.openPowerFeaturesLab()
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.indigo.opacity(0.14))
                            .frame(width: 36, height: 36)
                        Image(systemName: "sparkles.rectangle.stack.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.indigo)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Text(L10n.tr("onboarding.v2.done.labTitle", default: "Unlock 4 Power Features"))
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)

                            Text(L10n.tr("settings.guideLabBadge", default: "4 Skills"))
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(.indigo)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 1.5)
                                .background(Color.indigo.opacity(0.13), in: Capsule())
                        }

                        Text(
                            L10n.tr(
                                "onboarding.v2.done.labSubtitle",
                                default: "Practice Space preview & ⌘E edit, ⌃⌘V plain paste, ⌘-click multi-select, and ⇧⌘C Paste Stack in real panels."
                            )
                        )
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    }

                    Spacer(minLength: 6)

                    HStack(spacing: 4) {
                        Text(L10n.tr("onboarding.v2.done.labCTA", default: "Try Lab"))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10.5, weight: .bold))
                    }
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.accentColor.opacity(0.12), in: Capsule())
                    .fixedSize(horizontal: true, vertical: false)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color(nsColor: .windowBackgroundColor))
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.indigo.opacity(0.28), lineWidth: 1)
                }
                .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Footer

    private var footerBar: some View {
        HStack {
            if state.phase != .completed {
                Button(L10n.tr("onboarding.skip", default: "Skip")) {
                    controller.skip()
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
            }

            Spacer()

            if state.canGoBack {
                Button(L10n.tr("onboarding.back", default: "Back")) {
                    controller.goBack()
                }
                .keyboardShortcut(.leftArrow, modifiers: [])
            }

            if state.phase == .completed {
                Button(L10n.tr("onboarding.v2.done.startButton", default: "Start Using Paste It")) {
                    controller.finishCompleted()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
        }
        .frame(height: 28)
    }
}
