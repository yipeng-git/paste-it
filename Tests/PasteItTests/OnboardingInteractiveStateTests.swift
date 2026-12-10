import Testing
@testable import PasteItCore

@Suite("Interactive onboarding state machine")
struct OnboardingInteractiveStateTests {
    @Test func perKeyModifierUpdatesAreOrderIndependentAndClearOnBlur() {
        var state = OnboardingInteractiveState(accessibilityTrusted: false)

        state.updateModifiers(command: false, shift: true, control: false, option: false)
        #expect(state.visualState(for: .shift) == .pressed)
        #expect(state.visualState(for: .command) == .idle)
        #expect(state.visualState(for: .v) == .idle)

        state.updateModifiers(command: true, shift: true, control: false, option: false)
        #expect(state.visualState(for: .shift) == .pressed)
        #expect(state.visualState(for: .command) == .pressed)

        // Release Shift only — Command stays pressed.
        state.updateModifiers(command: true, shift: false, control: false, option: false)
        #expect(state.visualState(for: .shift) == .idle)
        #expect(state.visualState(for: .command) == .pressed)

        // Reverse order: Command then Shift, then V down/up.
        state.updateModifiers(command: true, shift: true, control: false, option: false)
        state.keyDown(.v)
        #expect(state.visualState(for: .v) == .pressed)
        state.keyUp(.v)
        #expect(state.visualState(for: .v) == .idle)

        // Window blur clears all pressed keys to prevent stuck keycaps.
        state.clearPressedKeys()
        #expect(state.visualState(for: .command) == .idle)
        #expect(state.visualState(for: .shift) == .idle)
    }

    @Test func justInTimeAccessibilityFlowAutoCompletesPasteOnGrant() {
        var state = OnboardingInteractiveState(accessibilityTrusted: false)
        #expect(state.phase == .copySample)
        #expect(state.phase.stepNumber == 1)

        // Step 1: ⌘C completes copy.
        state.markCopyCompleted(usedFallback: false)
        #expect(state.didInteractiveCopy)
        #expect(state.visualState(for: .command) == .completed)
        #expect(state.visualState(for: .c) == .completed)
        state.advanceToFocusAndOpen()
        #expect(state.phase == .focusAndOpen)
        #expect(state.phase.stepNumber == 2)

        // Step 2: Focus input, then ⇧⌘V opens timeline.
        state.setInputFocused(true)
        state.markTimelineOpened(viaHotkey: true)
        #expect(state.didHotkeyOpen)
        #expect(state.visualState(for: .shift) == .completed)
        #expect(state.visualState(for: .command) == .completed)
        #expect(state.visualState(for: .v) == .completed)
        state.advanceToPickAndPaste()
        #expect(state.phase == .pickAndPaste)
        #expect(state.phase.stepNumber == 3)

        // Step 3: Card activation without AX pauses at Just-in-Time Accessibility grant.
        let sample = "Sample clipboard snippet"
        let outcome = state.handleCardPasteAttempt(text: sample, accessibilityTrusted: false)
        #expect(outcome == .needsAccessibility)
        #expect(state.phase == .grantAccessibility)
        #expect(state.pendingClipText == sample)
        #expect(state.pastedText == nil)

        // Granting AX auto-fills the practice box and finishes onboarding.
        let delivered = state.handleAccessibilityGranted(fallbackText: "Fallback")
        #expect(delivered == sample)
        #expect(state.pastedText == sample)
        #expect(state.didGrantAXInOnboarding)
        #expect(state.didInteractivePaste)
        #expect(state.isAccessibilityTrusted)
        #expect(state.phase == .completed)
    }

    @Test func preAuthorizedAccessibilitySkipsPermissionPrompt() {
        var state = OnboardingInteractiveState(accessibilityTrusted: true)
        state.markCopyCompleted(usedFallback: false)
        state.advanceToFocusAndOpen()
        state.markTimelineOpened(viaHotkey: true)
        #expect(state.isInputFocused)
        state.advanceToPickAndPaste()

        let outcome = state.handleCardPasteAttempt(text: "Hello Paste It", accessibilityTrusted: true)
        #expect(outcome == .pastedImmediately)
        #expect(state.phase == .completed)
        #expect(state.pastedText == "Hello Paste It")
        #expect(!state.didGrantAXInOnboarding)
    }

    @Test func skippingAccessibilityFallsBackToManualCommandVPaste() {
        var state = OnboardingInteractiveState(accessibilityTrusted: false)
        state.markCopyCompleted(usedFallback: true)
        state.advanceToFocusAndOpen()
        state.markTimelineOpened(viaHotkey: false)
        state.advanceToPickAndPaste()

        let outcome = state.handleCardPasteAttempt(text: "Manual sample", accessibilityTrusted: false)
        #expect(outcome == .needsAccessibility)

        state.skipAccessibilityToCopyOnly()
        #expect(state.phase == .manualPasteFallback)
        #expect(state.skippedAXToCopyOnly)
        #expect(state.usedFallbackButton)

        // Empty paste is ignored.
        let emptyAccepted = state.handleManualPaste(text: "   ")
        #expect(!emptyAccepted)
        #expect(state.phase == .manualPasteFallback)

        // Real ⌘V text completes the step.
        let validAccepted = state.handleManualPaste(text: "Manual sample")
        #expect(validAccepted)
        #expect(state.phase == .completed)
        #expect(state.pastedText == "Manual sample")
        #expect(state.visualState(for: .command) == .completed)
        #expect(state.visualState(for: .v) == .completed)
    }

    @Test func goBackRewindsCleanlyBetweenSteps() {
        var state = OnboardingInteractiveState(accessibilityTrusted: false)
        #expect(!state.canGoBack)

        state.markCopyCompleted(usedFallback: false)
        state.advanceToFocusAndOpen()
        #expect(state.canGoBack)
        state.markTimelineOpened(viaHotkey: true)
        state.advanceToPickAndPaste()

        _ = state.handleCardPasteAttempt(text: "Clip", accessibilityTrusted: false)
        #expect(state.phase == .grantAccessibility)

        state.goBack()
        #expect(state.phase == .focusAndOpen)
        state.goBack()
        #expect(state.phase == .copySample)
    }
}
