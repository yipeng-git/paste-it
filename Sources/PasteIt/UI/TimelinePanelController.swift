import AppKit
import Carbon
import PasteItCore
import QuartzCore
import SwiftUI

enum TimelinePanelOpenSource: String {
    case hotkey
    case statusItem = "status_item"
    case menu
}

private enum PanelAnimation {
    case none
    case showing
    case hiding
}

@MainActor
final class TimelinePanelController: NSObject, NSWindowDelegate {
    private let appState: AppState
    private let pasteController: PasteController
    private var panel: NSPanel?
    private weak var searchTextField: NSTextField?
    private lazy var removalToastController = RemovalToastPanelController(appState: appState)
    private var globalOutsideClickMonitor: Any?
    private var localOutsideClickMonitor: Any?
    /// Slide-in / slide-out are distinct so hide can interrupt an in-flight show
    /// instead of no-oping and firing callers' completions immediately.
    private var panelAnimation: PanelAnimation = .none
    /// Bumped whenever a new show/hide animation starts; stale completions no-op.
    private var animationGeneration = 0
    private var pendingHideCompletions: [@Sendable () -> Void] = []
    /// True while we await clipboard ingest before the slide-in.
    private var isPreparingShow = false
    /// Prevents the slide-in completion block from clearing focus if the user already started searching.
    private var didFocusSearchSinceShow = false
    var onShow: (() -> Void)?
    var onPanelShown: ((TimelinePanelOpenSource) -> Void)?
    /// Ingest any pending clipboard change so ⇧⌘V right after copy shows the new card.
    var ingestBeforeShow: (() async -> Void)?
    /// Set by AppRuntime so outside-click dismiss can ignore detached preview / stack / onboarding windows.
    weak var detachedWindowController: ClipDetachedWindowController?
    weak var pasteStackPanelController: PasteStackPanelController?
    weak var onboardingWindowController: OnboardingWindowController?

    static let panelHeight: CGFloat = 320
    private let bottomInset: CGFloat = 12
    private let animationDuration: CFTimeInterval = 0.28

    init(appState: AppState, pasteController: PasteController) {
        self.appState = appState
        self.pasteController = pasteController
        super.init()
    }

    func toggle(source: TimelinePanelOpenSource) {
        if isPreparingShow || panel?.isVisible == true {
            isPreparingShow = false
            hide(reason: .hotkeyToggle)
        } else {
            show(source: source)
        }
    }

    var isVisible: Bool {
        panel?.isVisible == true
    }

    var visibleScreen: NSScreen? {
        guard let panel, panel.isVisible else { return nil }
        let center = NSPoint(x: panel.frame.midX, y: panel.frame.midY)
        return NSScreen.screens.first(where: { $0.frame.contains(center) }) ?? panel.screen
    }

    /// Build the hosting view and force one off-screen layout so the first ⇧⌘V isn't a cold mount.
    func prewarm() {
        guard panel == nil else { return }
        let panel = makePanel()
        self.panel = panel
        (panel as? FloatingTimelinePanel)?.searchTextField = searchTextField
        let finalFrame = targetFrame(for: panel)
        var parked = finalFrame
        parked.origin.y -= finalFrame.height + 80
        panel.alphaValue = 0
        panel.setFrame(parked, display: false)
        panel.orderFrontRegardless()
        panel.displayIfNeeded()
        panel.orderOut(nil)
        panel.alphaValue = 1
    }

    /// Screen frame of the floating timeline panel (bubble anchors above this).
    var panelFrame: NSRect? {
        panel?.frame
    }

    /// Clears first responder so space-bar / shortcuts aren't eaten by the search field.
    func resignFirstResponder() {
        panel?.makeFirstResponder(nil)
    }

    func registerSearchField(_ field: NSTextField?) {
        searchTextField = field
        (panel as? FloatingTimelinePanel)?.searchTextField = field
    }

    func focusSearchField(selectAll: Bool = true) {
        guard let panel, let field = searchTextField else { return }
        didFocusSearchSinceShow = true
        appState.dismissPreview()
        panel.makeKey()
        panel.makeFirstResponder(field)
        if selectAll, !field.stringValue.isEmpty, let editor = field.currentEditor() {
            editor.selectAll(nil)
        }
    }

    func restoreKeyFocus() {
        guard let panel, panel.isVisible else { return }
        panel.makeKey()
        panel.makeFirstResponder(nil)
    }

    func show(source: TimelinePanelOpenSource = .menu) {
        onShow?()
        // Ignore re-entrant show; hide-in-flight keeps sliding out (toggle will
        // see isVisible and call hide again, which just waits for that animation).
        guard panelAnimation == .none else { return }
        if isPreparingShow { return }
        isPreparingShow = true
        Task { @MainActor in
            await ingestBeforeShow?()
            guard self.isPreparingShow else { return }
            self.isPreparingShow = false
            // Store add() publishes on the next main turn. Pull the new clip in
            // now so the slide-in doesn't paint the old first card, then shuffle.
            self.appState.absorbNewestClipBeforePanelShow()
            self.performShow(source: source)
        }
    }

    func showPreservingContext() {
        guard panelAnimation == .none else { return }
        performShow(source: .menu, preserveContext: true)
    }

    private func performShow(source: TimelinePanelOpenSource, preserveContext: Bool = false) {
        let wasVisible = panel?.isVisible == true
        let panel = self.panel ?? makePanel()
        self.panel = panel
        (panel as? FloatingTimelinePanel)?.searchTextField = searchTextField
        didFocusSearchSinceShow = false
        if !preserveContext && !appState.isReadyForInstantShow() {
            appState.resetFiltersForPanelShow()
        }

        let finalFrame = targetFrame(for: panel)
        let startFrame: NSRect
        if let screen = screenForCurrentFocus() {
            startFrame = panelSlideOffscreenFrame(from: finalFrame, screen: screen)
        } else {
            var fallback = finalFrame
            fallback.origin.y -= finalFrame.height
            startFrame = fallback
        }
        panel.setFrame(startFrame, display: false)
        panel.alphaValue = 1

        // nonactivatingPanel + orderFrontRegardless keeps the previous app focused
        // so the user can immediately ⌘V after staging a clip (Paste-like).
        // makeKey() still allows the search field to accept typing.
        panel.orderFrontRegardless()
        panel.makeKey()
        // Prevent SwiftUI from parking first-responder in the search field.
        panel.makeFirstResponder(nil)
        startOutsideClickMonitoring()

        if !wasVisible {
            Analytics.beginPanelSession(
                source: source.rawValue,
                historyCount: appState.historyStore.clips.count
            )
        }
        onPanelShown?(source)

        animationGeneration += 1
        let generation = animationGeneration
        panelAnimation = .showing
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = animationDuration
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            panel.animator().setFrame(finalFrame, display: true)
        }, completionHandler: { [weak self] in
            Task { @MainActor in
                guard let self, generation == self.animationGeneration else { return }
                self.panelAnimation = .none
                // Defer out of the display-cycle flush — mutating @Published
                // mid-layout was crashing under exclusivity checking.
                DispatchQueue.main.async {
                    guard generation == self.animationGeneration else { return }
                    let isSearchFocused = (self.panel as? FloatingTimelinePanel)?.isSearchFocused == true
                    if !self.didFocusSearchSinceShow && self.appState.query.isEmpty && !isSearchFocused {
                        self.panel?.makeFirstResponder(nil)
                        self.appState.searchBlurRequest += 1
                    }
                    self.appState.warmTabCaches()
                    NSLog("PasteIt: timeline panel shown")
                }
            }
        })
    }

    private var closeReasonForHide: PanelCloseReason = .appDeactivate
    private var preserveContextForHide = false
    private var shouldEndAnalyticsSessionOnHide = true

    func hide(
        reason: PanelCloseReason = .appDeactivate,
        preserveContext: Bool = false,
        endAnalyticsSession: Bool = true,
        completion: (@Sendable () -> Void)? = nil
    ) {
        appState.removalFeedback.dismiss()
        removalToastController.hide(animated: false)
        if panelAnimation != .hiding {
            closeReasonForHide = reason
            preserveContextForHide = preserveContext
            shouldEndAnalyticsSessionOnHide = endAnalyticsSession
        } else if !endAnalyticsSession {
            shouldEndAnalyticsSessionOnHide = false
        }
        isPreparingShow = false
        if let completion {
            pendingHideCompletions.append(completion)
        }

        switch panelAnimation {
        case .hiding:
            // Already sliding out — wait for that animation, don't fake-complete.
            return
        case .showing:
            beginHide()
        case .none:
            guard let panel, panel.isVisible else {
                stopOutsideClickMonitoring()
                flushHideCompletions()
                return
            }
            beginHide()
        }
    }

    private func beginHide() {
        guard let panel else {
            panelAnimation = .none
            flushHideCompletions()
            return
        }

        // Preview bubble is timeline-anchored; dismiss it with the panel.
        if appState.previewClip != nil {
            appState.dismissPreview()
        }
        stopOutsideClickMonitoring()

        animationGeneration += 1
        let generation = animationGeneration
        panelAnimation = .hiding

        let endFrame: NSRect
        if let screen = panel.screen ?? screenForCurrentFocus() {
            endFrame = panelSlideOffscreenFrame(from: panel.frame, screen: screen)
        } else {
            var fallback = panel.frame
            fallback.origin.y -= fallback.height
            endFrame = fallback
        }

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.22
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            // From the current frame, so an interrupted slide-in reverses in place.
            panel.animator().setFrame(endFrame, display: true)
            // Fade alongside the slide: when a display below forces the slide to
            // clamp at the screen edge, the fade carries the dismissal.
            panel.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            Task { @MainActor in
                guard let self, generation == self.animationGeneration else { return }
                panel.orderOut(nil)
                panel.alphaValue = 1
                self.panelAnimation = .none
                let closeReason = self.closeReasonForHide
                self.closeReasonForHide = .appDeactivate
                let endAnalytics = self.shouldEndAnalyticsSessionOnHide
                self.shouldEndAnalyticsSessionOnHide = true
                if endAnalytics {
                    Analytics.endPanelSession(reason: closeReason)
                }
                if !self.preserveContextForHide { self.appState.prepareForNextPanelShow() }
                self.flushHideCompletions()
            }
        })
    }

    private func flushHideCompletions() {
        let completions = pendingHideCompletions
        pendingHideCompletions.removeAll()
        for completion in completions {
            completion()
        }
    }

    private func makePanel() -> NSPanel {
        let contentView = TimelineView(appState: appState, pasteController: pasteController)
        let hostingController = NSHostingController(rootView: contentView)
        hostingController.sizingOptions = []

        let panel = FloatingTimelinePanel(
            contentRect: NSRect(x: 0, y: 0, width: 1120, height: Self.panelHeight),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.title = "Paste It"
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        panel.contentViewController = hostingController
        panel.searchTextField = searchTextField
        panel.initialFirstResponder = nil
        panel.onMoveSelection = { [weak appState] direction in
            appState?.moveTimelineSelection(direction)
        }
        panel.onPlainPasteSelection = { [weak appState] in
            appState?.plainPasteSelectionRequest += 1
        }
        panel.onActivateSelection = { [weak appState] in
            appState?.activateSelectionRequest += 1
        }
        panel.onBeginDirectSearch = { [weak self] in
            guard let self, let field = self.searchTextField else { return false }
            self.didFocusSearchSinceShow = true
            self.appState.dismissPreview()
            return self.panel?.makeFirstResponder(field) ?? false
        }
        panel.onSearchEscape = { [weak self] in
            guard let self else { return }
            if !self.appState.query.isEmpty {
                self.appState.clearSearch()
            }
            self.resignFirstResponder()
        }
        panel.hasVisibleClips = { [weak appState] in
            !(appState?.visibleClips.isEmpty ?? true) || (appState?.hasPendingSearch == true)
        }
        panel.delegate = self
        panel.isMovableByWindowBackground = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isOpaque = false

        // AppKit-level continuous clip: SwiftUI glass alone does not clear the
        // rectangular hosting surface, which shows as opaque corner "ears".
        PanelCornerMask.apply(to: hostingController.view)
        PanelCornerMask.apply(to: panel.contentView)
        removalToastController.attach(to: panel)

        return panel
    }

    private func targetFrame(for panel: NSPanel) -> NSRect {
        guard let screen = screenForCurrentFocus() else {
            return panel.frame
        }
        // Sit just above the Dock / menu-safe area with a small breathing gap.
        let visibleFrame = screen.visibleFrame
        let width = min(1120, max(640, visibleFrame.width - 32))
        let height = Self.panelHeight
        let origin = NSPoint(
            x: visibleFrame.midX - width / 2,
            y: visibleFrame.minY + bottomInset
        )
        return NSRect(origin: origin, size: NSSize(width: width, height: height))
    }

    private func screenForCurrentFocus() -> NSScreen? {
        if let tutorialScreen = onboardingWindowController?.activeTutorialScreen {
            return tutorialScreen
        }
        let mouseLocation = NSEvent.mouseLocation
        return NSScreen.screens.first { screen in
            screen.frame.contains(mouseLocation)
        } ?? NSScreen.main
    }

    private func startOutsideClickMonitoring() {
        stopOutsideClickMonitoring()
        let mask: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]

        globalOutsideClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: mask) { [weak self] _ in
            Task { @MainActor in
                self?.hideIfMouseIsOutsidePanel()
            }
        }

        localOutsideClickMonitor = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self] event in
            guard let self else { return event }

            if self.shouldIgnoreOutsideClick(for: event) {
                return event
            }

            // Peek matrix: clicks on the timeline while a bubble is open.
            // Same card / chrome → dismiss; other card → let selection retarget the bubble.
            if self.appState.previewClip != nil,
               event.window === self.panel,
               event.type == .leftMouseDown {
                self.handlePreviewOpenPanelClick()
                return event
            }

            if event.window !== self.panel {
                self.hide(reason: .outsideClick)
            }
            return event
        }
    }

    /// Resolve Space-preview dismiss vs retarget from a click on the timeline panel.
    private func handlePreviewOpenPanelClick() {
        let point = NSEvent.mouseLocation
        if let hitID = ClipCardFrameRegistry.cardID(atScreenPoint: point) {
            if hitID == appState.previewClip?.id {
                appState.dismissPreview()
            }
            // Different card: SwiftUI card tap selects → syncPreviewToSelection retargets.
            return
        }
        // Toolbar / blank / gaps — leave the peeked context.
        appState.dismissPreview()
    }

    private func stopOutsideClickMonitoring() {
        if let globalOutsideClickMonitor {
            NSEvent.removeMonitor(globalOutsideClickMonitor)
        }
        if let localOutsideClickMonitor {
            NSEvent.removeMonitor(localOutsideClickMonitor)
        }
        globalOutsideClickMonitor = nil
        localOutsideClickMonitor = nil
    }

    private func hideIfMouseIsOutsidePanel() {
        guard let panel, panel.isVisible else { return }
        let mouse = NSEvent.mouseLocation
        if panel.frame.contains(mouse) { return }
        if removalToastController.visibleFrame?.contains(mouse) == true { return }
        // Clicks on detached preview / Paste Stack should not dismiss the timeline.
        // Only count *visible* windows — ordered-out panels keep their last frame and would
        // otherwise swallow outside clicks (especially a centered preview bubble).
        if let detached = detachedWindowController {
            for window in NSApp.windows where detached.owns(window) && window.isVisible && window.frame.contains(mouse) {
                return
            }
        }
        if let stackPanel = pasteStackPanelController, stackPanel.isVisible {
            for window in NSApp.windows where stackPanel.owns(window) && window.isVisible && window.frame.contains(mouse) {
                return
            }
        }
        if let onboarding = onboardingWindowController, onboarding.shouldKeepTimelineOpen {
            for window in NSApp.windows where onboarding.owns(window) && window.isVisible && window.frame.contains(mouse) {
                return
            }
        }
        hide(reason: .outsideClick)
    }

    /// Ignore outside-dismiss when the click lands on a detached preview window
    /// or any sheet/child of the timeline panel.
    private func shouldIgnoreOutsideClick(for event: NSEvent) -> Bool {
        guard let panel else { return false }
        if let window = event.window, detachedWindowController?.owns(window) == true {
            return true
        }
        if let window = event.window, pasteStackPanelController?.owns(window) == true {
            return true
        }
        if let window = event.window,
           let onboarding = onboardingWindowController,
           onboarding.shouldKeepTimelineOpen,
           onboarding.owns(window) {
            return true
        }
        guard let window = event.window else { return false }
        if window === panel { return false }
        if window.sheetParent === panel { return true }
        if panel.sheets.contains(where: { $0 === window }) { return true }
        if window.parent === panel { return true }
        return false
    }
}

private final class FloatingTimelinePanel: NSPanel {
    weak var searchTextField: NSTextField?
    var onMoveSelection: ((TimelineSelectionDirection) -> Void)?
    var onPlainPasteSelection: (() -> Void)?
    var onActivateSelection: (() -> Void)?
    var onBeginDirectSearch: (() -> Bool)?
    var onSearchEscape: (() -> Void)?
    var hasVisibleClips: (() -> Bool)?

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    var isSearchFocused: Bool { activeSearchEditor != nil }

    private var activeSearchEditor: NSTextView? {
        guard let field = searchTextField,
              let editor = firstResponder as? NSTextView,
              editor.delegate === field else {
            return nil
        }
        return editor
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if event.type == .keyDown, let editor = activeSearchEditor {
            let mods = event.modifierFlags.intersection([.command, .control, .option, .shift])
            if mods.isEmpty || mods == [.shift] {
                // Prevent hidden SwiftUI shortcuts (.space / .return / .escape) from stealing typing or IME keys.
                return false
            }
            if mods == [.command], let key = event.charactersIgnoringModifiers?.lowercased() {
                switch key {
                case "a":
                    editor.selectAll(nil)
                    return true
                case "c":
                    editor.copy(nil)
                    return true
                case "v":
                    editor.paste(nil)
                    return true
                case "x":
                    editor.cut(nil)
                    return true
                case "z":
                    editor.undoManager?.undo()
                    return true
                default:
                    break
                }
            } else if mods == [.command, .shift],
                      event.charactersIgnoringModifiers?.lowercased() == "z" {
                editor.undoManager?.redo()
                return true
            }
        }
        return super.performKeyEquivalent(with: event)
    }

    override func sendEvent(_ event: NSEvent) {
        if event.type == .keyDown, isKeyWindow, attachedSheet == nil {
            let mods = event.modifierFlags.intersection([.command, .control, .option, .shift])
            let keyCode = Int(event.keyCode)

            if let editor = activeSearchEditor {
                if !editor.hasMarkedText() {
                    if keyCode == kVK_Return || keyCode == kVK_ANSI_KeypadEnter {
                        if mods.isEmpty {
                            if !event.isARepeat, hasVisibleClips?() == true {
                                onActivateSelection?()
                            }
                            return
                        } else if mods == [.shift] {
                            if !event.isARepeat, hasVisibleClips?() == true {
                                onPlainPasteSelection?()
                            }
                            return
                        }
                    } else if keyCode == kVK_Escape, mods.isEmpty {
                        onSearchEscape?()
                        return
                    } else if (keyCode == kVK_UpArrow && mods.isEmpty)
                                || (mods == [.control] && event.charactersIgnoringModifiers?.lowercased() == "p") {
                        onMoveSelection?(.previous)
                        return
                    } else if (keyCode == kVK_DownArrow && mods.isEmpty)
                                || (mods == [.control] && event.charactersIgnoringModifiers?.lowercased() == "n") {
                        onMoveSelection?(.next)
                        return
                    }
                }
                super.sendEvent(event)
                return
            }

            if !(firstResponder is NSText) {
                if mods.isEmpty, keyCode == kVK_LeftArrow, let onMoveSelection {
                    onMoveSelection(.previous)
                    return
                }
                if mods.isEmpty, keyCode == kVK_RightArrow, let onMoveSelection {
                    onMoveSelection(.next)
                    return
                }
                if mods == [.shift],
                   (keyCode == kVK_Return || keyCode == kVK_ANSI_KeypadEnter),
                   let onPlainPasteSelection {
                    // AppKit skips `performKeyEquivalent` and `defaultButtonCell` for shift-only Return,
                    // so dispatch ⇧Return directly from the key panel instead of a hidden SwiftUI Button.
                    if !event.isARepeat {
                        onPlainPasteSelection()
                    }
                    return
                }
                if DirectSearchKeyFilter.shouldTrigger(
                    keyCode: keyCode,
                    charactersIgnoringModifiers: event.charactersIgnoringModifiers,
                    modifiers: directSearchModifiers(from: mods)
                ) {
                    // Synchronously focus the native NSTextField, then forward the original NSEvent
                    // so both ASCII and CJK IME receive the very first keystroke natively.
                    _ = onBeginDirectSearch?()
                }
            }
        }
        super.sendEvent(event)
    }

    private func directSearchModifiers(from flags: NSEvent.ModifierFlags) -> DirectSearchKeyFilter.ModifierFlags {
        var result: DirectSearchKeyFilter.ModifierFlags = []
        if flags.contains(.shift) { result.insert(.shift) }
        if flags.contains(.command) { result.insert(.command) }
        if flags.contains(.control) { result.insert(.control) }
        if flags.contains(.option) { result.insert(.option) }
        return result
    }
}
