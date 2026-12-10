import AppKit
import SwiftUI

/// Install / What's New / Feature Guide tutorial window.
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

    // Runtime dependencies injected by AppRuntime.start()
    private weak var appState: AppState?
    private var pasteController: PasteController?
    private weak var pasteboardMonitor: PasteboardMonitor?
    private weak var panelController: TimelinePanelController?
    private weak var hotkeyManager: HotkeyManager?

    var isVisible: Bool {
        window?.isVisible == true
    }

    var shouldKeepTimelineOpen: Bool {
        isVisible && (interactiveController?.shouldKeepTimelineOpen == true)
    }

    var isAwaitingOnboardingPaste: Bool {
        isVisible && (interactiveController?.isAwaitingOnboardingPaste == true)
    }

    func owns(_ candidate: NSWindow) -> Bool {
        window === candidate
    }

    func configure(
        appState: AppState,
        pasteController: PasteController,
        pasteboardMonitor: PasteboardMonitor,
        panelController: TimelinePanelController,
        hotkeyManager: HotkeyManager
    ) {
        self.appState = appState
        self.pasteController = pasteController
        self.pasteboardMonitor = pasteboardMonitor
        self.panelController = panelController
        self.hotkeyManager = hotkeyManager
    }

    func handleTimelineCardActivated(item: ClipItem, trigger: String) {
        interactiveController?.handleTimelineCardActivated(item: item, trigger: trigger)
    }

    func show(
        settings: AppSettings,
        flow: OnboardingFlow,
        source: String
    ) {
        interactiveController?.stop()
        interactiveController = nil

        self.settings = settings
        self.flow = flow
        let session = OnboardingAnalyticsHandle(source: source)
        self.analytics = session
        wasAccessory = NSApp.activationPolicy() == .accessory
        if wasAccessory {
            NSApp.setActivationPolicy(.regular)
        }

        let contentSize = targetSize(for: flow, settings: settings)
        let contentController = makeContentController(
            settings: settings,
            flow: flow,
            analytics: session
        )

        let title = "Paste It"
        if let existing = window {
            existing.title = title
            existing.setContentSize(contentSize)
            existing.minSize = contentSize
            existing.maxSize = contentSize
            existing.contentViewController = contentController
            positionWindow(existing, flow: flow, size: contentSize)
            NSApp.activate(ignoringOtherApps: true)
            existing.makeKeyAndOrderFront(nil)
            return
        }

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: contentSize),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = title
        window.contentViewController = contentController
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.isOpaque = true
        window.backgroundColor = .windowBackgroundColor
        window.setContentSize(contentSize)
        window.minSize = contentSize
        window.maxSize = contentSize
        self.window = window

        positionWindow(window, flow: flow, size: contentSize)
        NSApp.activate(ignoringOtherApps: true)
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

    private func targetSize(for flow: OnboardingFlow, settings: AppSettings) -> NSSize {
        if canUseInteractiveFlow(for: flow) {
            return NSSize(
                width: InteractiveOnboardingView.windowWidth,
                height: InteractiveOnboardingView.windowHeight
            )
        }
        return NSSize(width: 640, height: 500)
    }

    private func makeContentController(
        settings: AppSettings,
        flow: OnboardingFlow,
        analytics: OnboardingAnalyticsHandle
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
                    NSApp.activate(ignoringOtherApps: true)
                    self?.window?.makeKeyAndOrderFront(nil)
                },
                onFinished: { [weak self] in
                    self?.close()
                }
            )
            self.interactiveController = controller
            return NSHostingController(rootView: InteractiveOnboardingView(controller: controller))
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

    private func positionWindow(_ window: NSWindow, flow: OnboardingFlow, size: NSSize) {
        guard canUseInteractiveFlow(for: flow),
              let screen = window.screen ?? NSScreen.main ?? NSScreen.screens.first else {
            window.center()
            return
        }
        let visible = screen.visibleFrame
        let x = visible.midX - size.width / 2
        // Keep the onboarding window above the 320pt bottom timeline panel + breathing margin.
        let safeBottomFloor = visible.minY + TimelinePanelController.panelHeight + 28
        let centeredY = visible.midY - size.height / 2
        let maxTopY = visible.maxY - size.height - 16
        let y = min(max(centeredY, safeBottomFloor), max(visible.minY + 12, maxTopY))
        window.setFrameOrigin(NSPoint(x: x, y: y))
    }

    func windowWillClose(_ notification: Notification) {
        let metadata = interactiveController?.analyticsMetadata
        interactiveController?.stop()
        interactiveController = nil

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
