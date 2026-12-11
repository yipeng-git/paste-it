import AppKit
import PasteItCore
import SwiftUI

/// Install / What's New / Live-Panel Power Features Lab tutorial window.
/// Mirrors `SettingsWindowController` activation policy handling.
@MainActor
final class OnboardingWindowController: NSObject, NSWindowDelegate {
    static let shared = OnboardingWindowController()

    private var window: NSWindow?
    private var wasAccessory = true
    private var settings: AppSettings?
    private var flow: OnboardingFlow = .install
    private var analytics: OnboardingAnalyticsHandle?
    private var interactiveController: OnboardingInteractiveController?
    private var powerLabController: PowerFeaturesLabController?

    // Runtime dependencies injected by AppRuntime.start()
    private weak var appState: AppState?
    private var pasteController: PasteController?
    private weak var pasteboardMonitor: PasteboardMonitor?
    private weak var panelController: TimelinePanelController?
    private weak var pasteStackController: PasteStackController?
    private weak var hotkeyManager: HotkeyManager?

    var isVisible: Bool {
        window?.isVisible == true
    }

    /// Screen currently hosting an active interactive tutorial (`install` or `guide`),
    /// resolved from window frame geometry so Timeline and Paste Stack always pair on the same display.
    var activeTutorialScreen: NSScreen? {
        guard isVisible, (flow == .install || flow == .guide), let window else {
            return nil
        }
        let center = NSPoint(x: window.frame.midX, y: window.frame.midY)
        return NSScreen.screens.first(where: { $0.frame.contains(center) }) ?? window.screen
    }

    var coachHUDFrameIfActive: NSRect? {
        guard isVisible, flow == .guide, powerLabController != nil, let window else {
            return nil
        }
        return window.frame
    }

    var shouldKeepTimelineOpen: Bool {
        isVisible && (
            interactiveController?.shouldKeepTimelineOpen == true
            || powerLabController?.shouldKeepTimelineOpen == true
        )
    }

    var isAwaitingOnboardingPaste: Bool {
        isVisible && (interactiveController?.isAwaitingOnboardingPaste == true)
    }

    var isInterceptingPowerLabTimelinePaste: Bool {
        isVisible && (powerLabController?.interceptsTimelineActivation == true)
    }

    func owns(_ candidate: NSWindow) -> Bool {
        window === candidate
    }

    func configure(
        appState: AppState,
        pasteController: PasteController,
        pasteboardMonitor: PasteboardMonitor,
        panelController: TimelinePanelController,
        pasteStackController: PasteStackController,
        hotkeyManager: HotkeyManager
    ) {
        self.appState = appState
        self.pasteController = pasteController
        self.pasteboardMonitor = pasteboardMonitor
        self.panelController = panelController
        self.pasteStackController = pasteStackController
        self.hotkeyManager = hotkeyManager
    }

    func handleTimelineCardActivated(item: ClipItem, trigger: String) {
        interactiveController?.handleTimelineCardActivated(item: item, trigger: trigger)
    }

    func handlePowerLabTimelineActivation(
        items: [ClipItem],
        mode: PasteController.PasteMode,
        trigger: String
    ) -> Bool {
        powerLabController?.handleTimelineItemsActivated(
            items: items,
            mode: mode,
            trigger: trigger
        ) == true
    }

    func handlePowerLabGlobalShortcut(_ shortcut: PowerFeaturesLabController.InterceptedGlobalShortcut) -> Bool {
        powerLabController?.handleGlobalShortcutIfActive(shortcut) == true
    }

    func show(
        settings: AppSettings,
        flow: OnboardingFlow,
        source: String,
        initialLabModule: PowerFeatureModule = .previewAndEdit
    ) {
        let existingVisibleScreen: NSScreen? = {
            guard isVisible, let window = self.window else { return nil }
            let center = NSPoint(x: window.frame.midX, y: window.frame.midY)
            return NSScreen.screens.first(where: { $0.frame.contains(center) }) ?? window.screen
        }()

        interactiveController?.stop()
        interactiveController = nil
        powerLabController?.cleanUpPanelsOnClose()
        powerLabController?.stop()
        powerLabController = nil

        // Resolve the currently focused screen BEFORE closing Settings so re-opening
        // the Lab on a different monitor always lands on the active display instead of
        // the stale screen from `existing.screen`.
        let targetScreen = Self.resolveFocusedScreen(
            source: source,
            existingVisibleScreen: existingVisibleScreen
        )

        let shouldCloseSettingsAfterShow = (flow == .install || flow == .guide)
            && SettingsWindowController.shared.isVisible
        let inheritedAccessoryFromSettings = shouldCloseSettingsAfterShow
            ? SettingsWindowController.shared.consumeAccessoryRestorationFlagForHandoff()
            : false

        self.settings = settings
        self.flow = flow
        let session = OnboardingAnalyticsHandle(source: source)
        self.analytics = session
        if !isVisible {
            wasAccessory = inheritedAccessoryFromSettings || (NSApp.activationPolicy() == .accessory)
        } else if inheritedAccessoryFromSettings {
            wasAccessory = true
        }
        if NSApp.activationPolicy() == .accessory {
            NSApp.setActivationPolicy(.regular)
        }

        let contentSize = targetSize(for: flow, settings: settings)
        let contentController = makeContentController(
            settings: settings,
            flow: flow,
            analytics: session,
            initialLabModule: initialLabModule
        )

        let title = flow == .guide
            ? L10n.tr("lab.windowTitle", default: "Power Features Lab")
            : "Paste It"
        if let existing = window {
            existing.title = title
            existing.contentViewController = contentController
            existing.contentMinSize = contentSize
            existing.contentMaxSize = contentSize
            existing.setContentSize(contentSize)
            existing.contentView?.layoutSubtreeIfNeeded()
            powerLabController?.attach(window: existing)
            positionWindow(existing, on: targetScreen, flow: flow)
            bringWindowToFront(existing)
            if shouldCloseSettingsAfterShow {
                SettingsWindowController.shared.close()
            }
            powerLabController?.start()
            return
        }

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: contentSize),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = title
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.isOpaque = true
        window.backgroundColor = .windowBackgroundColor
        window.contentViewController = contentController
        window.contentMinSize = contentSize
        window.contentMaxSize = contentSize
        window.setContentSize(contentSize)
        window.contentView?.layoutSubtreeIfNeeded()
        self.window = window
        powerLabController?.attach(window: window)

        positionWindow(window, on: targetScreen, flow: flow)
        bringWindowToFront(window)
        if shouldCloseSettingsAfterShow {
            SettingsWindowController.shared.close()
        }
        powerLabController?.start()
    }

    private func bringWindowToFront(_ window: NSWindow) {
        NSRunningApplication.current.activate(options: [.activateAllWindows])
        NSApp.activate(ignoringOtherApps: true)
        window.orderFrontRegardless()
        window.makeKeyAndOrderFront(nil)
    }

    func close() {
        window?.close()
    }

    private func canUseInteractiveFlow(for flow: OnboardingFlow) -> Bool {
        flow == .install
            && appState != nil
            && pasteController != nil
            && pasteboardMonitor != nil
            && panelController != nil
            && hotkeyManager != nil
    }

    private func canUsePowerLabFlow(for flow: OnboardingFlow) -> Bool {
        flow == .guide
            && appState != nil
            && pasteController != nil
            && pasteboardMonitor != nil
            && panelController != nil
            && pasteStackController != nil
    }

    private func targetSize(for flow: OnboardingFlow, settings: AppSettings) -> NSSize {
        if canUseInteractiveFlow(for: flow) {
            return NSSize(
                width: InteractiveOnboardingView.windowWidth,
                height: InteractiveOnboardingView.windowHeight
            )
        }
        if canUsePowerLabFlow(for: flow) {
            return NSSize(
                width: PowerFeaturesLabView.windowWidth,
                height: PowerFeaturesLabView.windowHeight
            )
        }
        if flow == .update {
            return NSSize(
                width: WhatsNewUpgradeView.windowWidth,
                height: WhatsNewUpgradeView.windowHeight
            )
        }
        return NSSize(width: 640, height: 500)
    }

    private func makeContentController(
        settings: AppSettings,
        flow: OnboardingFlow,
        analytics: OnboardingAnalyticsHandle,
        initialLabModule: PowerFeatureModule
    ) -> NSViewController {
        if canUseInteractiveFlow(for: flow),
           let appState,
           let pasteController,
           let pasteboardMonitor,
           let panelController,
           let hotkeyManager {
            let controller = OnboardingInteractiveController(
                settings: settings,
                appState: appState,
                pasteController: pasteController,
                pasteboardMonitor: pasteboardMonitor,
                panelController: panelController,
                hotkeyManager: hotkeyManager,
                analytics: analytics,
                onActivateWindow: { [weak self] in
                    if let window = self?.window {
                        self?.bringWindowToFront(window)
                    }
                },
                onOpenPowerLab: { [weak self] in
                    self?.show(
                        settings: settings,
                        flow: .guide,
                        source: "onboarding_complete"
                    )
                },
                onFinished: { [weak self] in
                    self?.close()
                }
            )
            self.interactiveController = controller
            return NSHostingController(rootView: InteractiveOnboardingView(controller: controller))
        }

        if canUsePowerLabFlow(for: flow),
           let appState,
           let pasteController,
           let pasteboardMonitor,
           let panelController,
           let pasteStackController {
            let lab = PowerFeaturesLabController(
                settings: settings,
                appState: appState,
                pasteController: pasteController,
                pasteboardMonitor: pasteboardMonitor,
                panelController: panelController,
                pasteStackController: pasteStackController,
                analytics: analytics,
                initialModule: initialLabModule,
                onActivateWindow: { [weak self] in
                    if let window = self?.window {
                        self?.bringWindowToFront(window)
                    }
                },
                onFinished: { [weak self] in
                    self?.close()
                }
            )
            self.powerLabController = lab
            return FirstMouseHostingController(
                rootView: PowerFeaturesLabView(controller: lab),
                initialSize: NSSize(
                    width: PowerFeaturesLabView.windowWidth,
                    height: PowerFeaturesLabView.windowHeight
                )
            )
        }

        if flow == .update {
            let upgradeView = WhatsNewUpgradeView(
                settings: settings,
                analytics: analytics,
                onOpenLab: { [weak self] module in
                    self?.show(
                        settings: settings,
                        flow: .guide,
                        source: "whats_new_lab",
                        initialLabModule: module
                    )
                },
                onReplayBasics: { [weak self] in
                    self?.show(
                        settings: settings,
                        flow: .install,
                        source: "whats_new_basics"
                    )
                },
                onDismiss: { [weak self] in
                    self?.close()
                }
            )
            return FirstMouseHostingController(
                rootView: upgradeView,
                initialSize: NSSize(
                    width: WhatsNewUpgradeView.windowWidth,
                    height: WhatsNewUpgradeView.windowHeight
                )
            )
        }

        let root = OnboardingView(
            settings: settings,
            flow: flow,
            analytics: analytics
        ) { [weak self] in
            self?.close()
        }
        return NSHostingController(rootView: root)
    }

    private static func resolveFocusedScreen(
        source: String,
        existingVisibleScreen: NSScreen? = nil
    ) -> NSScreen? {
        if source == "onboarding_complete" || source == "whats_new_lab" || source == "whats_new_basics",
           let existingVisibleScreen {
            return existingVisibleScreen
        }
        if source == "settings", let settingsScreen = SettingsWindowController.shared.visibleScreen {
            return settingsScreen
        }
        let mouseLocation = NSEvent.mouseLocation
        if let mouseScreen = NSScreen.screens.first(where: { $0.frame.contains(mouseLocation) }) {
            return mouseScreen
        }
        if let keyWindow = NSApp.keyWindow, keyWindow.isVisible, let keyScreen = keyWindow.screen {
            return keyScreen
        }
        return NSScreen.main ?? NSScreen.screens.first
    }

    private func positionWindow(_ window: NSWindow, on targetScreen: NSScreen?, flow: OnboardingFlow) {
        guard let screen = targetScreen ?? Self.resolveFocusedScreen(source: "") else {
            window.center()
            return
        }
        let visible = screen.visibleFrame
        let frameSize = window.frame.size

        if canUsePowerLabFlow(for: flow) {
            let x = visible.midX - frameSize.width / 2
            // Position once comfortably in the upper-middle zone of the focused screen
            // (leaving room for the 320pt bottom timeline + ~180pt Space preview bubble below,
            // without gluing the window to the top menu bar). Never move when switching tabs.
            let safeFloorAboveBubble = visible.minY + TimelinePanelController.panelHeight + 184
            let comfortableMidY = visible.midY - frameSize.height / 2 + 40
            let maxTopY = visible.maxY - frameSize.height - 24
            let y = min(max(comfortableMidY, safeFloorAboveBubble), max(visible.minY + 24, maxTopY))
            window.setFrame(NSRect(origin: NSPoint(x: x, y: y), size: frameSize), display: true)
            return
        }

        if canUseInteractiveFlow(for: flow) {
            let x = visible.midX - frameSize.width / 2
            // Keep the onboarding window above the 320pt bottom timeline panel + breathing margin.
            let safeBottomFloor = visible.minY + TimelinePanelController.panelHeight + 28
            let centeredY = visible.midY - frameSize.height / 2
            let maxTopY = visible.maxY - frameSize.height - 16
            let y = min(max(centeredY, safeBottomFloor), max(visible.minY + 12, maxTopY))
            window.setFrame(NSRect(origin: NSPoint(x: x, y: y), size: frameSize), display: true)
            return
        }

        let x = visible.midX - frameSize.width / 2
        let y = visible.midY - frameSize.height / 2
        window.setFrame(NSRect(origin: NSPoint(x: x, y: y), size: frameSize), display: true)
    }

    func windowWillClose(_ notification: Notification) {
        let metadata = interactiveController?.analyticsMetadata ?? powerLabController?.analyticsMetadata
        interactiveController?.stop()
        interactiveController = nil
        powerLabController?.cleanUpPanelsOnClose()
        powerLabController?.stop()
        powerLabController = nil

        analytics?.markDismissedIfNeeded(metadata: metadata)
        analytics = nil
        if let settings {
            switch flow {
            case .install:
                if !settings.hasCompletedOnboarding {
                    settings.hasCompletedOnboarding = true
                }
                settings.seenWhatsNewContentVersion = AppSettings.currentWhatsNewContentVersion
            case .update:
                settings.seenWhatsNewContentVersion = AppSettings.currentWhatsNewContentVersion
            case .guide:
                break
            }
        }
        guard wasAccessory else { return }
        if SettingsWindowController.shared.isVisible { return }
        NSApp.setActivationPolicy(.accessory)
    }
}

/// Ensures buttons and skill tabs inside the Coach HUD respond on the very first click
/// even while the non-activating bottom `TimelinePanel` or `Space` preview bubble holds key focus.
@MainActor
private final class FirstMouseHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }
}

@MainActor
private final class FirstMouseHostingController<Content: View>: NSViewController {
    private let rootView: Content
    private let initialSize: NSSize

    init(rootView: Content, initialSize: NSSize) {
        self.rootView = rootView
        self.initialSize = initialSize
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        let hostingView = FirstMouseHostingView(rootView: rootView)
        // Prevent SwiftUI content mutations from pushing intrinsic-size updates to NSWindow.
        hostingView.sizingOptions = []
        hostingView.frame = NSRect(origin: .zero, size: initialSize)
        view = hostingView
    }
}
