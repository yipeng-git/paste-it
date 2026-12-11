import AppKit
import Carbon
import Combine
import PasteItCore
import SwiftUI

/// Drives the 4-module live-panel Power Features Lab (`flow == .guide`).
/// Coordinates a compact top Coach HUD with Paste It's real `TimelinePanelController`,
/// real `ClipQuickPreview` Space bubble, and real right-edge `PasteStackPanelController`.
@MainActor
final class PowerFeaturesLabController: ObservableObject {
    enum InterceptedGlobalShortcut {
        case pastePlain
        case togglePasteStack
    }

    @Published private(set) var state: PowerFeaturesLabState
    @Published var richPracticeAttributedText: NSAttributedString = NSAttributedString()
    @Published var richEditorFocusToken: Int = 0
    @Published var pendingPlainInsertText: String?
    @Published var pendingPlainInsertToken: Int = 0
    @Published var activeStackFieldFocus: Int? = nil
    @Published private(set) var accessibilityTrusted: Bool
    @Published private(set) var isCapturePaused: Bool

    private let settings: AppSettings
    private let appState: AppState
    private let pasteController: PasteController
    private let pasteboardMonitor: PasteboardMonitor
    private let panelController: TimelinePanelController
    private let pasteStackController: PasteStackController
    private let analytics: OnboardingAnalyticsHandle
    private let onActivateWindow: () -> Void
    private let onFinished: () -> Void

    private weak var hostWindow: NSWindow?
    private var localMonitor: Any?
    private var resignObserver: NSObjectProtocol?
    private var activeObserver: NSObjectProtocol?
    private var cancellables = Set<AnyCancellable>()
    private var chordClearTask: Task<Void, Never>?
    private var moduleSetupTask: Task<Void, Never>?
    private var setupGeneration: Int = 0
    private var isStopped = false

    private var previewBaselinesByClipID: [UUID: String] = [:]
    private var didSeedMultiSelectClips = false
    private var didInteractWithPasteStackInLab = false

    var defaultPreviewSample: String {
        L10n.tr("lab.m0.sampleText", default: "Design sync — Thu 3:00 PM · Room B")
    }

    var richSampleText: String {
        L10n.tr("lab.m1.sampleRichText", default: "Q4 Launch — Ship Clean Copy")
    }

    var multiSelectSeedSnippets: [String] {
        [
            "ORD-2026-8841",
            "alex@paste-it.app",
            "Alex Chen"
        ]
    }

    var stackSampleSnippets: [(label: String, value: String)] {
        [
            (L10n.tr("lab.m3.field1", default: "Name"), "Alex Chen"),
            (L10n.tr("lab.m3.field2", default: "Email"), "alex@paste-it.app")
        ]
    }

    init(
        settings: AppSettings,
        appState: AppState,
        pasteController: PasteController,
        pasteboardMonitor: PasteboardMonitor,
        panelController: TimelinePanelController,
        pasteStackController: PasteStackController,
        analytics: OnboardingAnalyticsHandle,
        initialModule: PowerFeatureModule = .previewAndEdit,
        onActivateWindow: @escaping () -> Void,
        onFinished: @escaping () -> Void
    ) {
        let seed = L10n.tr("lab.m0.sampleText", default: "Design sync — Thu 3:00 PM · Room B")
        var initialState = PowerFeaturesLabState(initialPreviewText: seed)
        if initialModule != .previewAndEdit {
            initialState.selectModule(initialModule)
        }
        self.state = initialState
        self.accessibilityTrusted = SystemPasteSynthesizer.isAccessibilityTrusted
        self.isCapturePaused = settings.capturePaused
        self.settings = settings
        self.appState = appState
        self.pasteController = pasteController
        self.pasteboardMonitor = pasteboardMonitor
        self.panelController = panelController
        self.pasteStackController = pasteStackController
        self.analytics = analytics
        self.onActivateWindow = onActivateWindow
        self.onFinished = onFinished
    }

    var shouldKeepTimelineOpen: Bool {
        !isStopped && state.currentModule != .pasteStack
    }

    var interceptsTimelineActivation: Bool {
        guard !isStopped else { return false }
        switch state.currentModule {
        case .plainPaste, .multiSelect:
            return true
        case .previewAndEdit, .pasteStack:
            return false
        }
    }

    var hasActivePasteStackTap: Bool {
        pasteStackController.hasActivePasteInterceptTap
    }

    var hasQueuedPasteStackItems: Bool {
        !pasteStackController.items.isEmpty
    }

    func attach(window: NSWindow?) {
        self.hostWindow = window
    }

    func start() {
        stop()
        isStopped = false
        refreshPermissionsAndSettings()
        analytics.markStarted()
        analytics.markStep(state.currentModule.analyticsStepName)

        installEventMonitors()
        bindRealPanelTelemetry()
        scheduleRealPanelSetup(for: state.currentModule)
    }

    func stop() {
        isStopped = true
        moduleSetupTask?.cancel()
        moduleSetupTask = nil
        chordClearTask?.cancel()
        chordClearTask = nil
        cancellables.removeAll()

        if let localMonitor {
            NSEvent.removeMonitor(localMonitor)
            self.localMonitor = nil
        }
        if let resignObserver {
            NotificationCenter.default.removeObserver(resignObserver)
            self.resignObserver = nil
        }
        if let activeObserver {
            NotificationCenter.default.removeObserver(activeObserver)
            self.activeObserver = nil
        }
    }

    /// Cleans up transient open floating overlays when the Lab window closes so
    /// leftover Paste Stack items do not intercept `⌘V` in external apps afterward.
    func cleanUpPanelsOnClose() {
        appState.dismissPreview()
        if panelController.isVisible {
            panelController.hide()
        }
        if didInteractWithPasteStackInLab && (pasteStackController.isCollecting || !pasteStackController.items.isEmpty) {
            pasteStackController.close()
        }
    }

    var analyticsMetadata: [String: Any] {
        [
            "flow": "power_features_lab",
            "lab_mastered_count": state.masteredCount
        ]
    }

    private func refreshPermissionsAndSettings() {
        accessibilityTrusted = SystemPasteSynthesizer.isAccessibilityTrusted
        isCapturePaused = settings.capturePaused
    }

    // MARK: - Live Telemetry Subscriptions

    private func bindRealPanelTelemetry() {
        settings.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                self.isCapturePaused = self.settings.capturePaused
            }
            .store(in: &cancellables)

        // Module 0: Real Space Quick Preview open/close
        appState.$previewClip
            .receive(on: DispatchQueue.main)
            .sink { [weak self] clip in
                guard let self, !self.isStopped else { return }
                if let clip, self.previewBaselinesByClipID[clip.id] == nil {
                    self.previewBaselinesByClipID[clip.id] = clip.plainText
                }
                self.state.syncLivePreview(isOpen: clip != nil, clipText: clip?.plainText)
                if clip != nil && self.state.currentModule == .previewAndEdit {
                    self.scheduleChordReset()
                }
            }
            .store(in: &cancellables)

        // Module 0: Real ⌘E / Edit button pressed
        appState.$previewEditRequest
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self, !self.isStopped else { return }
                if let clip = self.appState.previewClip, self.previewBaselinesByClipID[clip.id] == nil {
                    self.previewBaselinesByClipID[clip.id] = clip.plainText
                }
                self.state.noteLiveEditStarted()
                self.scheduleChordReset()
            }
            .store(in: &cancellables)

        // Module 0: Real HistoryStore edit committed from ClipQuickPreview
        appState.historyStore.changes
            .receive(on: DispatchQueue.main)
            .sink { [weak self] change in
                guard let self, !self.isStopped, !change.contentIDs.isEmpty else { return }
                for editedID in change.contentIDs {
                    guard let clip = self.appState.historyStore.clips.first(where: { $0.id == editedID }),
                          clip.primaryType != .image else {
                        continue
                    }
                    let baseline = self.previewBaselinesByClipID[editedID]
                    if baseline == nil || baseline != clip.plainText {
                        self.previewBaselinesByClipID[editedID] = clip.plainText
                        self.state.noteLiveClipEdited(clip.plainText)
                        self.scheduleChordReset()
                    }
                }
            }
            .store(in: &cancellables)

        // Module 2: Real Timeline multi-select state
        Publishers.CombineLatest(appState.$selectedClipID, appState.$selectedClipIDs)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _, _ in
                guard let self, !self.isStopped else { return }
                self.syncMultiSelectTelemetry()
            }
            .store(in: &cancellables)

        appState.$visibleClips
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self, !self.isStopped else { return }
                self.syncMultiSelectTelemetry()
            }
            .store(in: &cancellables)

        // Module 3: Real PasteStackController state
        Publishers.CombineLatest3(
            pasteStackController.$isCollecting,
            pasteStackController.$direction,
            pasteStackController.$items
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] isCollecting, direction, items in
            guard let self, !self.isStopped else { return }
            if isCollecting || !items.isEmpty {
                self.didInteractWithPasteStackInLab = true
            }
            let titles = items.map(\.title)
            let wasEmptyQueue = self.state.stackQueue.isEmpty
            self.state.syncLivePasteStack(
                isCollecting: isCollecting,
                isFIFO: direction == .oldestFirst,
                itemTitles: titles
            )
            if self.state.currentModule == .pasteStack {
                if wasEmptyQueue && !titles.isEmpty {
                    self.focusFirstEmptyStackField()
                }
                self.scheduleChordReset()
            }
        }
        .store(in: &cancellables)
    }

    private func syncMultiSelectTelemetry() {
        let titles = appState.orderedSelectedClips.map { clip in
            let line = clip.plainText
                .replacingOccurrences(of: "\n", with: " ")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return line.isEmpty ? clip.title : String(line.prefix(34))
        }
        state.syncLiveMultiSelection(titles: titles)
    }

    private func installEventMonitors() {
        let mask: NSEvent.EventTypeMask = [.flagsChanged, .keyDown, .keyUp]
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self] event in
            guard let self, !self.isStopped else { return event }
            return self.handleLocalEvent(event)
        }

        resignObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didResignActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.state.clearPressedKeys()
            }
        }

        activeObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refreshPermissionsAndSettings()
            }
        }
    }

    // MARK: - Global & Timeline Interception Hooks

    /// Handles `⌃⌘V` (`pastePlain`) and observes `⇧⌘C` (`togglePasteStack`) while the Lab is open.
    /// - For `⌃⌘V`: snapshots the real rich clipboard, delivers stripped plain text into the
    ///   Coach HUD's rich-text practice box, and restores the rich clipboard without closing the timeline.
    /// - For `⇧⌘C`: returns `false` so `AppRuntime` toggles the real right-edge Paste Stack panel!
    func handleGlobalShortcutIfActive(_ shortcut: InterceptedGlobalShortcut) -> Bool {
        guard !isStopped, hostWindow?.isVisible == true else { return false }

        switch shortcut {
        case .pastePlain:
            if state.currentModule != .plainPaste {
                state.selectModule(.plainPaste)
                analytics.markStep(PowerFeatureModule.plainPaste.analyticsStepName)
                Task { @MainActor [weak self] in
                    guard let self, !self.isStopped else { return }
                    self.setupGeneration += 1
                    let gen = self.setupGeneration
                    await self.prepareRealPanels(for: .plainPaste, generation: gen)
                    self.executeRealPlainPasteIntoPracticeBox(viaShiftReturn: false)
                }
            } else {
                executeRealPlainPasteIntoPracticeBox(viaShiftReturn: false)
            }
            return true

        case .togglePasteStack:
            didInteractWithPasteStackInLab = true
            if state.currentModule != .pasteStack {
                state.selectModule(.pasteStack)
                analytics.markStep(PowerFeatureModule.pasteStack.analyticsStepName)
                appState.dismissPreview()
                if panelController.isVisible {
                    panelController.hide()
                }
            }
            // Let AppRuntime toggle the REAL PasteStackController & right-edge panel!
            return false
        }
    }

    /// Intercepts `Return`, `⇧Return`, `⌘1–9`, or double-click on the real bottom Timeline
    /// during Module 1 (`.plainPaste`) and Module 2 (`.multiSelect`) so the clips land directly
    /// inside the Coach HUD's practice input instead of failing the external-PID guard.
    func handleTimelineItemsActivated(
        items: [ClipItem],
        mode: PasteController.PasteMode,
        trigger: String
    ) -> Bool {
        guard !isStopped, hostWindow?.isVisible == true else { return false }

        switch state.currentModule {
        case .plainPaste:
            guard let targetItem = items.first else { return false }
            let viaShiftReturn = (mode == .plainText || trigger == "shift_return")
            if viaShiftReturn {
                Task { @MainActor [weak self] in
                    guard let self, !self.isStopped else { return }
                    let snapshot = self.pasteController.snapshotGeneralPasteboard()
                    _ = await self.pasteController.copyToPasteboardAsync(targetItem, mode: .plainText)
                    let plain = self.pasteController.plainTextFromGeneralPasteboard() ?? targetItem.plainText
                    if let snapshot {
                        _ = self.pasteController.restoreGeneralPasteboard(snapshot)
                    }
                    self.deliverPlainTextToRichEditor(plain, viaShiftReturn: true)
                }
            } else {
                // Normal Return on a rich clip: paste its rich content so the user sees the difference!
                Task { @MainActor [weak self] in
                    guard let self, !self.isStopped else { return }
                    _ = await self.pasteController.copyToPasteboardAsync(targetItem, mode: .normal)
                    self.onActivateWindow()
                    self.richEditorFocusToken += 1
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.04) {
                        NSApp.sendAction(#selector(NSText.paste(_:)), to: nil, from: nil)
                    }
                }
            }
            return true

        case .multiSelect:
            let lines = items.map(\.plainText)
            let viaShiftReturn = (mode == .plainText || trigger == "shift_return")
            let accepted = state.commitLiveMultiSelectPaste(lines: lines, viaShiftReturn: viaShiftReturn)
            if accepted {
                onActivateWindow()
                scheduleChordReset()
            }
            return true

        case .previewAndEdit, .pasteStack:
            return false
        }
    }

    // MARK: - Module Setup on Real Panels

    private func scheduleRealPanelSetup(for module: PowerFeatureModule) {
        moduleSetupTask?.cancel()
        setupGeneration += 1
        let generation = setupGeneration

        moduleSetupTask = Task { @MainActor [weak self] in
            guard let self, !self.isStopped, generation == self.setupGeneration else { return }
            await self.prepareRealPanels(for: module, generation: generation)
        }
    }

    private func prepareRealPanels(for module: PowerFeatureModule, generation: Int) async {
        refreshPermissionsAndSettings()

        switch module {
        case .previewAndEdit:
            if didInteractWithPasteStackInLab && (pasteStackController.isCollecting || !pasteStackController.items.isEmpty) {
                pasteStackController.close()
            }
            if !settings.capturePaused && !state.didSaveInlineEdit {
                await capturePlainTextIntoRealTimeline(defaultPreviewSample)
            }
            guard !isStopped, generation == setupGeneration else { return }
            openRealTimelineOnDefaultTab(focusTimeline: true)
            if let editable = appState.visibleClips.first(where: { $0.supportsBubbleEditing }) {
                appState.selectOnly(editable.id)
                previewBaselinesByClipID[editable.id] = editable.plainText
            }

        case .plainPaste:
            appState.dismissPreview()
            if didInteractWithPasteStackInLab && (pasteStackController.isCollecting || !pasteStackController.items.isEmpty) {
                pasteStackController.close()
            }
            if !settings.capturePaused {
                await captureRichSampleIntoRealTimeline()
            }
            guard !isStopped, generation == setupGeneration else { return }
            openRealTimelineOnDefaultTab(focusTimeline: false)
            if let first = appState.visibleClips.first {
                appState.selectOnly(first.id)
            }
            onActivateWindow()
            richEditorFocusToken += 1

        case .multiSelect:
            appState.dismissPreview()
            if didInteractWithPasteStackInLab && (pasteStackController.isCollecting || !pasteStackController.items.isEmpty) {
                pasteStackController.close()
            }
            if !settings.capturePaused && !didSeedMultiSelectClips {
                for snippet in multiSelectSeedSnippets {
                    await capturePlainTextIntoRealTimeline(snippet)
                    guard !isStopped, generation == setupGeneration else { return }
                }
                didSeedMultiSelectClips = true
            }
            guard !isStopped, generation == setupGeneration else { return }
            openRealTimelineOnDefaultTab(focusTimeline: true)
            if let first = appState.visibleClips.first {
                appState.selectOnly(first.id)
            }
            syncMultiSelectTelemetry()

        case .pasteStack:
            appState.dismissPreview()
            if panelController.isVisible {
                panelController.hide()
            }
            onActivateWindow()
            if !state.stackQueue.isEmpty {
                focusFirstEmptyStackField()
            }
        }
    }

    private func openRealTimelineOnDefaultTab(focusTimeline: Bool) {
        if appState.selectedTab != .timeline || appState.selectedFilter != .all || !appState.query.isEmpty {
            appState.prepareForNextPanelShow()
        }
        appState.absorbNewestClipBeforePanelShow()
        if !panelController.isVisible {
            panelController.showPreservingContext()
        }
        if focusTimeline {
            panelController.restoreKeyFocus()
        }
    }

    private func capturePlainTextIntoRealTimeline(_ text: String) async {
        let pb = NSPasteboard.general
        pb.clearContents()
        // Write without `pasteboardMonitor.suppress` so PasteboardMonitor ingests
        // into the user's real HistoryStore (and Paste Stack when collecting).
        pb.setString(text, forType: .string)
        await pasteboardMonitor.flushPendingCapture()
    }

    private func captureRichSampleIntoRealTimeline() async {
        let text = richSampleText
        let font = NSFont.boldSystemFont(ofSize: 18)
        let fg = NSColor(srgbRed: 0.36, green: 0.13, blue: 0.71, alpha: 1.0)
        let bg = NSColor(srgbRed: 0.95, green: 0.91, blue: 1.00, alpha: 1.0)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: fg,
            .backgroundColor: bg
        ]
        let attributed = NSAttributedString(string: text, attributes: attrs)
        let fullRange = NSRange(location: 0, length: attributed.length)
        let rtf = try? attributed.data(
            from: fullRange,
            documentAttributes: [.documentType: NSAttributedString.DocumentType.rtf]
        )
        let escaped = text
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
        let html = "<span style=\"font-size:18px;font-weight:700;color:#5B21B6;background-color:#F3E8FF;padding:2px 6px;border-radius:4px;\">\(escaped)</span>"

        let pb = NSPasteboard.general
        pb.clearContents()
        if let rtf {
            pb.setData(rtf, forType: .rtf)
        }
        pb.setString(html, forType: .html)
        pb.setString(text, forType: .string)
        await pasteboardMonitor.flushPendingCapture()
    }

    // MARK: - UI Actions

    func resumeCaptureFromBanner() {
        settings.capturePaused = false
        isCapturePaused = false
        scheduleRealPanelSetup(for: state.currentModule)
    }

    func openAccessibilitySettings() {
        SystemPasteSynthesizer.openAccessibilitySettings()
    }

    func selectModule(_ module: PowerFeatureModule) {
        guard state.currentModule != module else {
            scheduleRealPanelSetup(for: module)
            return
        }
        state.selectModule(module)
        analytics.markStep(module.analyticsStepName)
        scheduleRealPanelSetup(for: module)
    }

    func advanceOrFinish() {
        if state.currentModule == .pasteStack {
            finish()
        } else {
            state.advanceToNextModule()
            analytics.markStep(state.currentModule.analyticsStepName)
            scheduleRealPanelSetup(for: state.currentModule)
        }
    }

    func resetAll() {
        let seed = defaultPreviewSample
        didSeedMultiSelectClips = false
        richPracticeAttributedText = NSAttributedString()
        activeStackFieldFocus = nil
        if pasteStackController.isCollecting || !pasteStackController.items.isEmpty {
            pasteStackController.close()
        }
        appState.dismissPreview()
        state.resetAll(previewText: seed)
        analytics.markStep(state.currentModule.analyticsStepName)
        scheduleRealPanelSetup(for: state.currentModule)
    }

    func finish() {
        let outcome = state.masteredCount > 0 ? "completed" : "skipped"
        analytics.markFinished(outcome: outcome, metadata: analyticsMetadata)
        cleanUpPanelsOnClose()
        stop()
        onFinished()
    }

    // Module 0 helpers
    func focusRealTimelineForPreview() {
        openRealTimelineOnDefaultTab(focusTimeline: true)
    }

    func triggerRealSpacePreview() {
        openRealTimelineOnDefaultTab(focusTimeline: true)
        appState.togglePreviewForSelectedClip()
    }

    func triggerRealInlineEdit() {
        openRealTimelineOnDefaultTab(focusTimeline: false)
        _ = appState.beginEditingSelectedClip()
    }

    // Module 1 helpers
    func noteFormattedPasteInRichEditor() {
        state.noteFormattedPasteObserved()
        scheduleChordReset()
    }

    func notePlainPasteInRichEditor(text: String) {
        state.triggerPlainPaste(pastedText: text, viaTimelineShiftReturn: false)
        scheduleChordReset()
    }

    func clearRichPracticeEditor() {
        richPracticeAttributedText = NSAttributedString()
        richEditorFocusToken += 1
    }

    func executeRealPlainPasteIntoPracticeBox(viaShiftReturn: Bool) {
        let snapshot = pasteController.snapshotGeneralPasteboard()
        let plain = pasteController.plainTextFromGeneralPasteboard() ?? richSampleText
        _ = pasteController.writePlainTextToGeneralPasteboard(plain, markTransient: true)
        if let snapshot {
            _ = pasteController.restoreGeneralPasteboard(snapshot)
        }
        deliverPlainTextToRichEditor(plain, viaShiftReturn: viaShiftReturn)
    }

    private func deliverPlainTextToRichEditor(_ plain: String, viaShiftReturn: Bool) {
        onActivateWindow()
        pendingPlainInsertText = plain
        pendingPlainInsertToken += 1
        richEditorFocusToken += 1
        state.triggerPlainPaste(pastedText: plain, viaTimelineShiftReturn: viaShiftReturn)
        scheduleChordReset()
    }

    // Module 3 helpers
    func toggleRealPasteStack() {
        didInteractWithPasteStackInLab = true
        pasteStackController.toggle()
    }

    func copyStackSnippet(index: Int) {
        guard stackSampleSnippets.indices.contains(index) else { return }
        didInteractWithPasteStackInLab = true
        if !pasteStackController.isCollecting {
            pasteStackController.open()
        }
        let value = stackSampleSnippets[index].value
        state.noteSnippetCopied(index: index)
        Task { @MainActor [weak self] in
            guard let self, !self.isStopped else { return }
            await self.capturePlainTextIntoRealTimeline(value)
            self.focusFirstEmptyStackField()
        }
        scheduleChordReset()
    }

    /// Fallback used when Accessibility is not granted (`hasActivePasteInterceptTap == false`):
    /// stages the next item from the real `PasteStackController` onto the pasteboard right before `paste:`.
    @discardableResult
    func stageNextFromRealStackForInProcessFallback() -> Bool {
        guard !pasteStackController.hasActivePasteInterceptTap,
              !pasteStackController.items.isEmpty else {
            return false
        }
        return pasteStackController.stageNext()
    }

    func handleStackFieldTextChanged(index: Int, newValue: String) {
        guard state.stackFormFields.indices.contains(index) else { return }
        let oldValue = state.stackFormFields[index]
        guard oldValue != newValue else { return }

        let becameNonEmpty = oldValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let fromStack = becameNonEmpty && state.maxObservedStackDepth > 0
        state.updateStackFormField(index: index, value: newValue, fromStackPop: fromStack)

        if becameNonEmpty {
            let nextIndex = index + 1
            if state.stackFormFields.indices.contains(nextIndex),
               state.stackFormFields[nextIndex].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                DispatchQueue.main.async { [weak self] in
                    self?.activeStackFieldFocus = nextIndex
                }
            }
            if fromStack {
                scheduleChordReset()
            }
        }
    }

    func clearStackPracticeFields() {
        state.clearStackFormFields()
        activeStackFieldFocus = 0
    }

    private func focusFirstEmptyStackField() {
        if let idx = state.stackFormFields.firstIndex(where: {
            $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }) {
            activeStackFieldFocus = idx
        }
    }

    // MARK: - Local Key Tracking & Convenience Forwarding

    private func handleLocalEvent(_ event: NSEvent) -> NSEvent? {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

        switch event.type {
        case .flagsChanged:
            state.updateModifiers(
                command: flags.contains(.command),
                shift: flags.contains(.shift),
                control: flags.contains(.control),
                option: flags.contains(.option)
            )
            return event

        case .keyDown:
            state.updateModifiers(
                command: flags.contains(.command),
                shift: flags.contains(.shift),
                control: flags.contains(.control),
                option: flags.contains(.option)
            )
            if let token = Self.token(for: event.keyCode) {
                state.keyDown(token)
            }

            // Only forward convenience keys when the Coach HUD window itself is key
            // (so we never interfere with typing inside ClipQuickPreview or Timeline search).
            if let hostWindow, NSApp.keyWindow === hostWindow {
                let isEditingText = (hostWindow.firstResponder is NSText)
                if handleCoachWindowKeyDown(event: event, flags: flags, isEditingText: isEditingText) {
                    return nil
                }
            }
            return event

        case .keyUp:
            state.updateModifiers(
                command: flags.contains(.command),
                shift: flags.contains(.shift),
                control: flags.contains(.control),
                option: flags.contains(.option)
            )
            if let token = Self.token(for: event.keyCode) {
                state.keyUp(token)
            }
            return event

        default:
            return event
        }
    }

    private func handleCoachWindowKeyDown(
        event: NSEvent,
        flags: NSEvent.ModifierFlags,
        isEditingText: Bool
    ) -> Bool {
        let code = Int(event.keyCode)

        switch state.currentModule {
        case .previewAndEdit:
            // If user clicked the Coach HUD and pressed Space, drive the real Timeline preview!
            if code == kVK_Space, flags.isEmpty, !isEditingText {
                if !event.isARepeat {
                    triggerRealSpacePreview()
                }
                return true
            }

        case .plainPaste:
            break

        case .multiSelect:
            if (code == kVK_Return || code == kVK_ANSI_KeypadEnter), !isEditingText {
                let viaShift = flags.contains(.shift)
                _ = handleTimelineItemsActivated(
                    items: appState.orderedSelectedClips,
                    mode: viaShift ? .plainText : .normal,
                    trigger: viaShift ? "shift_return" : "return"
                )
                return true
            }

        case .pasteStack:
            // Physical ⌘C when no text selection is active copies the next sample chip into the real stack!
            if code == kVK_ANSI_C,
               flags.contains(.command),
               !flags.contains(.shift),
               !flags.contains(.control),
               !flags.contains(.option) {
                if let textView = hostWindow?.firstResponder as? NSTextView,
                   textView.selectedRange().length > 0 {
                    return false
                }
                if !event.isARepeat,
                   let nextIdx = state.nextAvailableSnippetIndex(totalCount: stackSampleSnippets.count) {
                    copyStackSnippet(index: nextIdx)
                    return true
                }
            }
        }
        return false
    }

    private func scheduleChordReset() {
        chordClearTask?.cancel()
        chordClearTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(720))
            guard !Task.isCancelled else { return }
            self?.state.clearCompletedChord()
        }
    }

    private static func token(for keyCode: UInt16) -> InteractiveKeyToken? {
        switch Int(keyCode) {
        case kVK_ANSI_C: return .c
        case kVK_ANSI_V: return .v
        case kVK_ANSI_E: return .e
        case kVK_ANSI_T: return .t
        case kVK_Space: return .space
        case kVK_Return, kVK_ANSI_KeypadEnter: return .returnKey
        default: return nil
        }
    }
}
