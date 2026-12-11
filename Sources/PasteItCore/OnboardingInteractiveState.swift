import Foundation

/// Keyboard tokens rendered in interactive onboarding keycaps.
public enum InteractiveKeyToken: String, CaseIterable, Hashable, Sendable {
    case command
    case shift
    case control
    case option
    case c
    case v
    case t
    case e
    case space
    case returnKey

    public var symbol: String {
        switch self {
        case .command: return "⌘"
        case .shift: return "⇧"
        case .control: return "⌃"
        case .option: return "⌥"
        case .c: return "C"
        case .v: return "V"
        case .t: return "T"
        case .e: return "E"
        case .space: return "Space"
        case .returnKey: return "↩"
        }
    }

    public var isModifier: Bool {
        switch self {
        case .command, .shift, .control, .option:
            return true
        case .c, .v, .t, .e, .space, .returnKey:
            return false
        }
    }
}

public enum KeycapVisualState: Equatable, Sendable {
    case idle
    case pressed
    case completed
}

/// Interactive onboarding state machine phases.
///
/// User-visible progress stays 3 steps:
/// 1. `copySample` (`⌘C` to copy a synthetic sample)
/// 2. `focusAndOpen` (focus practice input + `⇧⌘V` to open real timeline)
/// 3. `pickAndPaste` → optional `grantAccessibility` / `manualPasteFallback` → `completed`
public enum OnboardingInteractivePhase: String, Equatable, Sendable {
    case copySample
    case focusAndOpen
    case pickAndPaste
    case grantAccessibility
    case manualPasteFallback
    case completed

    public var analyticsName: String {
        switch self {
        case .copySample: return "try_copy"
        case .focusAndOpen: return "open_timeline"
        case .pickAndPaste: return "paste_clip"
        case .grantAccessibility: return "grant_accessibility"
        case .manualPasteFallback: return "manual_paste_fallback"
        case .completed: return "completed"
        }
    }

    public var stepNumber: Int {
        switch self {
        case .copySample: return 1
        case .focusAndOpen: return 2
        case .pickAndPaste, .grantAccessibility, .manualPasteFallback, .completed:
            return 3
        }
    }
}

public enum OnboardingPasteAttemptOutcome: Equatable, Sendable {
    case pastedImmediately
    case needsAccessibility
    case needsManualPaste
}

/// Pure, testable state machine for the 3-step interactive onboarding flow.
public struct OnboardingInteractiveState: Equatable, Sendable {
    public private(set) var phase: OnboardingInteractivePhase = .copySample
    public private(set) var isInputFocused = false
    public private(set) var pressedKeys: Set<InteractiveKeyToken> = []
    public private(set) var completedChord: Set<InteractiveKeyToken> = []
    public private(set) var pastedText: String?
    public private(set) var pendingClipText: String?
    public var isAccessibilityTrusted: Bool
    public var hotkeyRegistrationFailed: Bool

    // Non-sensitive analytics attributes
    public let axTrustedAtStart: Bool
    public private(set) var didGrantAXInOnboarding = false
    public private(set) var skippedAXToCopyOnly = false
    public private(set) var didInteractiveCopy = false
    public private(set) var didHotkeyOpen = false
    public private(set) var didInteractivePaste = false
    public private(set) var usedFallbackButton = false

    public init(
        accessibilityTrusted: Bool = false,
        hotkeyRegistrationFailed: Bool = false
    ) {
        self.isAccessibilityTrusted = accessibilityTrusted
        self.axTrustedAtStart = accessibilityTrusted
        self.hotkeyRegistrationFailed = hotkeyRegistrationFailed
    }

    public func visualState(for token: InteractiveKeyToken) -> KeycapVisualState {
        if completedChord.contains(token) {
            return .completed
        }
        if pressedKeys.contains(token) {
            return .pressed
        }
        return .idle
    }

    public mutating func updateModifiers(
        command: Bool,
        shift: Bool,
        control: Bool,
        option: Bool
    ) {
        syncModifier(.command, isPressed: command)
        syncModifier(.shift, isPressed: shift)
        syncModifier(.control, isPressed: control)
        syncModifier(.option, isPressed: option)
    }

    private mutating func syncModifier(_ token: InteractiveKeyToken, isPressed: Bool) {
        if isPressed {
            pressedKeys.insert(token)
        } else {
            pressedKeys.remove(token)
        }
    }

    public mutating func keyDown(_ token: InteractiveKeyToken) {
        pressedKeys.insert(token)
    }

    public mutating func keyUp(_ token: InteractiveKeyToken) {
        pressedKeys.remove(token)
    }

    public mutating func clearPressedKeys() {
        pressedKeys.removeAll()
    }

    public mutating func markCopyCompleted(usedFallback: Bool) {
        guard phase == .copySample else { return }
        if usedFallback {
            usedFallbackButton = true
        } else {
            didInteractiveCopy = true
        }
        completedChord = [.command, .c]
        pressedKeys.removeAll()
    }

    public mutating func advanceToFocusAndOpen() {
        guard phase == .copySample else { return }
        completedChord.removeAll()
        pressedKeys.removeAll()
        isInputFocused = false
        phase = .focusAndOpen
    }

    public mutating func setInputFocused(_ focused: Bool) {
        isInputFocused = focused
    }

    public mutating func markTimelineOpened(viaHotkey: Bool) {
        guard phase == .focusAndOpen else { return }
        // Even if the user pressed ⇧⌘V before clicking the box, treat focus as satisfied
        // so the real timeline popup advances smoothly instead of dead-ending.
        isInputFocused = true
        if viaHotkey {
            didHotkeyOpen = true
        } else {
            usedFallbackButton = true
        }
        completedChord = [.shift, .command, .v]
        pressedKeys.removeAll()
    }

    public mutating func advanceToPickAndPaste() {
        guard phase == .focusAndOpen else { return }
        completedChord.removeAll()
        pressedKeys.removeAll()
        phase = .pickAndPaste
    }

    @discardableResult
    public mutating func handleCardPasteAttempt(
        text: String,
        accessibilityTrusted: Bool
    ) -> OnboardingPasteAttemptOutcome {
        isAccessibilityTrusted = accessibilityTrusted
        if accessibilityTrusted {
            pastedText = text
            pendingClipText = nil
            didInteractivePaste = true
            completedChord = [.returnKey]
            pressedKeys.removeAll()
            phase = .completed
            return .pastedImmediately
        }

        pendingClipText = text
        completedChord.removeAll()
        pressedKeys.removeAll()

        if skippedAXToCopyOnly {
            phase = .manualPasteFallback
            return .needsManualPaste
        }

        phase = .grantAccessibility
        return .needsAccessibility
    }

    @discardableResult
    public mutating func handleAccessibilityGranted(fallbackText: String) -> String? {
        isAccessibilityTrusted = true
        if !axTrustedAtStart {
            didGrantAXInOnboarding = true
        }
        guard phase == .grantAccessibility else { return nil }
        let resolved = pendingClipText ?? fallbackText
        pastedText = resolved
        pendingClipText = nil
        didInteractivePaste = true
        completedChord = [.returnKey]
        pressedKeys.removeAll()
        phase = .completed
        return resolved
    }

    public mutating func skipAccessibilityToCopyOnly() {
        guard phase == .grantAccessibility else { return }
        skippedAXToCopyOnly = true
        usedFallbackButton = true
        completedChord.removeAll()
        pressedKeys.removeAll()
        phase = .manualPasteFallback
    }

    @discardableResult
    public mutating func handleManualPaste(text: String) -> Bool {
        guard phase == .manualPasteFallback else { return false }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        pastedText = text
        pendingClipText = nil
        didInteractivePaste = true
        completedChord = [.command, .v]
        pressedKeys.removeAll()
        phase = .completed
        return true
    }

    public var canGoBack: Bool {
        switch phase {
        case .focusAndOpen, .pickAndPaste, .grantAccessibility, .manualPasteFallback:
            return true
        case .copySample, .completed:
            return false
        }
    }

    public mutating func goBack() {
        completedChord.removeAll()
        pressedKeys.removeAll()
        switch phase {
        case .focusAndOpen:
            isInputFocused = false
            phase = .copySample
        case .pickAndPaste, .grantAccessibility, .manualPasteFallback:
            phase = .focusAndOpen
        case .copySample, .completed:
            break
        }
    }

    public func analyticsMetadata(selectedModeRaw: String) -> [String: Any] {
        [
            "ax_trusted_at_start": axTrustedAtStart,
            "did_grant_ax_in_onboarding": didGrantAXInOnboarding,
            "skipped_ax_to_copy_only": skippedAXToCopyOnly,
            "ax_trusted_at_finish": isAccessibilityTrusted,
            "did_interactive_copy": didInteractiveCopy,
            "did_hotkey_open": didHotkeyOpen,
            "did_interactive_paste": didInteractivePaste,
            "used_fallback_button": usedFallbackButton,
            "paste_mode_selected": selectedModeRaw
        ]
    }
}
