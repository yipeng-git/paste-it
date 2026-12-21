import AppKit
import Combine
import Foundation
import PasteItCore

/// Coordinates live keyboard feedback, real Paste It runtime actions, and Just-in-Time Accessibility polling.
@MainActor
final class OnboardingInteractiveController: ObservableObject {
    @Published private(set) var state: OnboardingInteractiveState
    @Published private(set) var showHotkeyFallbackHint: Bool
    @Published var manualPasteDraft: String = ""
    @Published var launchAtLogin: Bool

    let sampleText: String

    private let settings: AppSettings
    private let pasteController: PasteController
    private let appState: AppState
    private let pasteboardMonitor: PasteboardMonitor
    private let panelController: TimelinePanelController
    private let hotkeyManager: HotkeyManager
    private let analytics: OnboardingAnalyticsHandle
    private let onActivateWindow: () -> Void
    private let onOpenPowerLab: () -> Void
    private let onFinished: () -> Void

    private let keyMonitor = OnboardingKeyEventMonitor()
    private var axPollTimer: Timer?
    private var axActiveObserver: NSObjectProtocol?
    private var fallbackHintTimer: Timer?
    private var transitionTask: Task<Void, Never>?

    private var triggeredCopyViaButton = false
    private var triggeredOpenViaButton = false
    private var isStopped = false

    init(
        settings: AppSettings,
        appState: AppState,
        pasteController: PasteController,
        pasteboardMonitor: PasteboardMonitor,
        panelController: TimelinePanelController,
        hotkeyManager: HotkeyManager,
        analytics: OnboardingAnalyticsHandle,
        onActivateWindow: @escaping () -> Void,
        onOpenPowerLab: @escaping () -> Void = {},
        onFinished: @escaping () -> Void
    ) {
        let trusted = SystemPasteSynthesizer.isAccessibilityTrusted
        let hotkeyFailed = !hotkeyManager.didRegisterShowTimelineHotKey
        self.state = OnboardingInteractiveState(
            accessibilityTrusted: trusted,
            hotkeyRegistrationFailed: hotkeyFailed
        )
        self.showHotkeyFallbackHint = hotkeyFailed
        self.launchAtLogin = LaunchAtLoginManager.isEnabled
        self.sampleText = L10n.tr(
            "onboarding.interactive.sampleClip",
            default: "Paste It saves your copies locally — ready whenever you need them."
        )
        self.settings = settings
        self.appState = appState
        self.pasteController = pasteController
        self.pasteboardMonitor = pasteboardMonitor
        self.panelController = panelController
        self.hotkeyManager = hotkeyManager
        self.analytics = analytics
        self.onActivateWindow = onActivateWindow
        self.onOpenPowerLab = onOpenPowerLab
        self.onFinished = onFinished
    }

    var shouldKeepTimelineOpen: Bool {
        !isStopped && state.phase == .pickAndPaste
    }

    var isAwaitingOnboardingPaste: Bool {
        !isStopped && state.phase == .pickAndPaste
    }

    var showTimelineShortcutDisplay: String {
        settings.hotKeyBinding(for: .showTimeline)
            .displayString(layoutTranslator: HotKeyBinding.translateKeyCodeWithCurrentLayout)
    }

    var showTimelineShortcutBinding: HotKeyBinding {
        settings.hotKeyBinding(for: .showTimeline)
    }

    var isDefaultShowTimelineShortcut: Bool {
        settings.isDefaultHotKey(for: .showTimeline)
    }

    var analyticsMetadata: [String: Any] {
        state.analyticsMetadata(selectedModeRaw: settings.timelinePrimaryAction.rawValue)
    }

    func start() {
        isStopped = false
        analytics.markStarted()
        analytics.markStep(state.phase.analyticsName)

        keyMonitor.onModifiersChanged = { [weak self] cmd, shift, ctrl, opt in
            self?.state.updateModifiers(command: cmd, shift: shift, control: ctrl, option: opt)
        }
        keyMonitor.onKeyDown = { [weak self] token in
            self?.state.keyDown(token)
        }
        keyMonitor.onKeyUp = { [weak self] token in
            self?.state.keyUp(token)
        }
        keyMonitor.onClearKeys = { [weak self] in
            self?.state.clearPressedKeys()
        }
        keyMonitor.onCommandCTriggered = { [weak self] in
            self?.handleCommandCInCopyStep() ?? false
        }
        keyMonitor.start()

        pasteboardMonitor.onClipCaptured = { [weak self] in
            self?.handleClipCaptured()
        }
        panelController.onPanelShown = { [weak self] source in
            self?.handleTimelineShown(source: source)
        }
    }

    func stop() {
        guard !isStopped else { return }
        isStopped = true
        transitionTask?.cancel()
        transitionTask = nil
        stopAXPolling()
        stopHotkeyFallbackTimer()
        keyMonitor.stop()
        pasteboardMonitor.onClipCaptured = nil
        panelController.onPanelShown = nil
    }

    // MARK: - Step 1: Copy Sample (⌘C)

    func copySampleWithButton() {
        guard state.phase == .copySample else { return }
        triggeredCopyViaButton = true
        writeSampleToPasteboardAndCapture()
    }

    private func handleCommandCInCopyStep() -> Bool {
        guard state.phase == .copySample else { return false }
        triggeredCopyViaButton = false
        writeSampleToPasteboardAndCapture()
        return true
    }

    private func writeSampleToPasteboardAndCapture() {
        let pb = NSPasteboard.general
        pb.clearContents()
        // Intentionally write without calling `pasteboardMonitor.suppress(changeCount:)`
        // so PasteboardMonitor captures the clip into HistoryStore just like a normal ⌘C.
        pb.setString(sampleText, forType: .string)
        Task { @MainActor [weak self] in
            await self?.pasteboardMonitor.flushPendingCapture()
        }
    }

    private func handleClipCaptured() {
        guard !isStopped, state.phase == .copySample else { return }
        state.markCopyCompleted(usedFallback: triggeredCopyViaButton)
        schedulePhaseTransition(delayNanoseconds: 380_000_000) { [weak self] in
            guard let self, self.state.phase == .copySample else { return }
            self.state.advanceToFocusAndOpen()
            self.analytics.markStep(self.state.phase.analyticsName)
            self.startHotkeyFallbackTimerIfNeeded()
        }
    }

    // MARK: - Step 2: Focus Input & Open Timeline (⇧⌘V)

    func markPracticeBoxFocused() {
        guard state.phase == .focusAndOpen else { return }
        state.setInputFocused(true)
    }

    func openTimelineWithButton() {
        guard state.phase == .focusAndOpen else { return }
        triggeredOpenViaButton = true
        panelController.show(source: .menu)
    }

    private func handleTimelineShown(source: TimelinePanelOpenSource) {
        guard !isStopped, state.phase == .focusAndOpen else { return }
        stopHotkeyFallbackTimer()
        let viaHotkey = (source == .hotkey) && !triggeredOpenViaButton
        triggeredOpenViaButton = false
        state.markTimelineOpened(viaHotkey: viaHotkey)

        schedulePhaseTransition(delayNanoseconds: 380_000_000) { [weak self] in
            guard let self, self.state.phase == .focusAndOpen else { return }
            self.state.advanceToPickAndPaste()
            self.analytics.markStep(self.state.phase.analyticsName)
        }
    }

    private func startHotkeyFallbackTimerIfNeeded() {
        stopHotkeyFallbackTimer()
        if state.hotkeyRegistrationFailed {
            showHotkeyFallbackHint = true
            return
        }
        showHotkeyFallbackHint = false
        let timer = Timer(timeInterval: 6.0, repeats: false) { [weak self] _ in
            Task { @MainActor in
                guard let self, !self.isStopped, self.state.phase == .focusAndOpen else { return }
                self.showHotkeyFallbackHint = true
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        fallbackHintTimer = timer
    }

    private func stopHotkeyFallbackTimer() {
        fallbackHintTimer?.invalidate()
        fallbackHintTimer = nil
    }

    // MARK: - Step 3: Pick Card → Just-in-Time Accessibility → Auto-Paste

    func handleTimelineCardActivated(item: ClipItem, trigger: String) {
        guard !isStopped, state.phase == .pickAndPaste else { return }
        let fallbackText = sampleText
        let candidateText = item.plainText.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedText = candidateText.isEmpty ? fallbackText : item.plainText

        Task { @MainActor [weak self] in
            guard let self, !self.isStopped else { return }
            _ = await self.pasteController.copyToPasteboardAsync(item, mode: .normal)
            Analytics.clipStaged(
                mode: "normal",
                trigger: trigger,
                clipType: item.primaryType.rawValue,
                tab: "default",
                ageBucket: Analytics.Buckets.age(since: item.createdAt)
            )
            self.appState.notePromoteAfterHide(item)
            self.panelController.hide(preserveContext: false, endAnalyticsSession: true)

            let trusted = SystemPasteSynthesizer.isAccessibilityTrusted
            let outcome = self.state.handleCardPasteAttempt(
                text: resolvedText,
                accessibilityTrusted: trusted
            )
            self.analytics.markStep(self.state.phase.analyticsName)

            switch outcome {
            case .pastedImmediately:
                self.settings.timelinePrimaryAction = .paste
                self.onActivateWindow()
            case .needsAccessibility:
                self.onActivateWindow()
                self.startAXPolling()
            case .needsManualPaste:
                self.manualPasteDraft = ""
                self.onActivateWindow()
            }
        }
    }

    func openAccessibilitySettings() {
        SystemPasteSynthesizer.openAccessibilitySettings()
        startAXPolling()
    }

    func skipAccessibilityToCopyOnly() {
        stopAXPolling()
        settings.timelinePrimaryAction = .copyOnly
        manualPasteDraft = ""
        state.skipAccessibilityToCopyOnly()
        analytics.markStep(state.phase.analyticsName)
    }

    func handleManualPasteInputChanged(_ newValue: String) {
        guard state.phase == .manualPasteFallback else { return }
        if state.handleManualPaste(text: newValue) {
            analytics.markStep(state.phase.analyticsName)
        }
    }

    private func startAXPolling() {
        stopAXPolling()
        refreshAXStatus()
        guard state.phase == .grantAccessibility else { return }

        let timer = Timer(timeInterval: 0.6, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refreshAXStatus()
            }
        }
        timer.tolerance = 0.1
        RunLoop.main.add(timer, forMode: .common)
        axPollTimer = timer

        axActiveObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refreshAXStatus()
            }
        }
    }

    private func stopAXPolling() {
        axPollTimer?.invalidate()
        axPollTimer = nil
        if let axActiveObserver {
            NotificationCenter.default.removeObserver(axActiveObserver)
            self.axActiveObserver = nil
        }
    }

    private func refreshAXStatus() {
        guard !isStopped, state.phase == .grantAccessibility else {
            stopAXPolling()
            return
        }
        guard SystemPasteSynthesizer.isAccessibilityTrusted else { return }
        stopAXPolling()
        settings.timelinePrimaryAction = .paste
        _ = state.handleAccessibilityGranted(fallbackText: sampleText)
        analytics.markStep(state.phase.analyticsName)
        onActivateWindow()
    }

    // MARK: - Navigation & Completion

    func goBack() {
        guard state.canGoBack else { return }
        transitionTask?.cancel()
        transitionTask = nil
        stopAXPolling()
        stopHotkeyFallbackTimer()
        if panelController.isVisible {
            panelController.hide(preserveContext: false, endAnalyticsSession: true)
        }
        state.goBack()
        analytics.markStep(state.phase.analyticsName)
        if state.phase == .focusAndOpen {
            startHotkeyFallbackTimerIfNeeded()
        }
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        LaunchAtLoginManager.setEnabled(enabled)
        settings.launchAtLogin = enabled
        launchAtLogin = LaunchAtLoginManager.isEnabled
    }

    func finishCompleted() {
        stop()
        analytics.markFinished(outcome: "completed", metadata: analyticsMetadata)
        stampCompletion()
        onFinished()
    }

    func openPowerFeaturesLab() {
        stop()
        analytics.markFinished(outcome: "completed", metadata: analyticsMetadata)
        stampCompletion()
        onOpenPowerLab()
    }

    func skip() {
        let meta = analyticsMetadata
        stop()
        if panelController.isVisible {
            panelController.hide(preserveContext: false, endAnalyticsSession: true)
        }
        analytics.markFinished(outcome: "skipped", metadata: meta)
        stampCompletion()
        onFinished()
    }

    private func stampCompletion() {
        settings.hasCompletedOnboarding = true
        settings.seenWhatsNewContentVersion = AppSettings.currentWhatsNewContentVersion
    }

    private func schedulePhaseTransition(
        delayNanoseconds: UInt64,
        action: @escaping @MainActor () -> Void
    ) {
        transitionTask?.cancel()
        transitionTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: delayNanoseconds)
            guard let self, !Task.isCancelled, !self.isStopped else { return }
            action()
        }
    }
}
