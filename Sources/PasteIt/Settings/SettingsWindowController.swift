import AppKit
import SwiftUI
import PasteItCore

/// Menu-bar (LSUIElement) apps often get a blank SwiftUI `Settings` scene.
/// Host preferences in an explicit `NSWindow` instead.
@MainActor
final class SettingsWindowController: NSObject, NSWindowDelegate {
    static let shared = SettingsWindowController()

    private var window: NSWindow?
    private var wasAccessory = true
    private var activationObserver: NSObjectProtocol?
    private var pendingPresentationToken = UUID()

    var isVisible: Bool {
        window?.isVisible == true
    }

    var visibleScreen: NSScreen? {
        guard isVisible, let window else { return nil }
        let center = NSPoint(x: window.frame.midX, y: window.frame.midY)
        return NSScreen.screens.first(where: { $0.frame.contains(center) }) ?? window.screen
    }

    func show(appState: AppState) {
        cancelPendingPresentation()
        let targetScreen = Self.resolveTargetScreen(appState: appState)
        let wasAlreadyVisible = isVisible
        if !wasAlreadyVisible {
            wasAccessory = NSApp.activationPolicy() == .accessory
        }
        if wasAccessory && NSApp.activationPolicy() == .accessory {
            NSApp.setActivationPolicy(.regular)
        }

        let window = self.window ?? makeWindow(appState: appState)
        self.window = window
        if let targetScreen {
            ensureWindow(window, on: targetScreen, forceDisplay: wasAlreadyVisible)
        }
        if !wasAlreadyVisible {
            // Settle SwiftUI NavigationSplitView + unified toolbar + sidebar thickness
            // and render the backing store off-screen before mapping the window.
            if let hosting = window.contentViewController as? SettingsHostingController {
                hosting.prepareInitialLayout()
            }
            window.contentView?.layoutSubtreeIfNeeded()
            window.displayIfNeeded()
        }

        NSRunningApplication.current.activate(options: [.activateAllWindows])
        NSApp.activate(ignoringOtherApps: true)

        if wasAlreadyVisible || NSApp.isActive {
            window.makeKeyAndOrderFront(nil)
            return
        }

        // Wait briefly for the `.accessory -> .regular` WindowServer activation handshake
        // before mapping the window so frame #1 renders directly with active key-window
        // border, shadow, and Liquid Glass rim instead of flashing from inactive to active.
        let token = UUID()
        pendingPresentationToken = token
        activationObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification,
            object: NSApp,
            queue: .main
        ) { [weak self, weak window] _ in
            Task { @MainActor in
                guard let self, self.pendingPresentationToken == token else { return }
                self.cancelPendingPresentation()
                window?.makeKeyAndOrderFront(nil)
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self, weak window] in
            guard let self, self.pendingPresentationToken == token else { return }
            self.cancelPendingPresentation()
            guard let window else { return }
            NSApp.activate(ignoringOtherApps: true)
            window.orderFrontRegardless()
            window.makeKeyAndOrderFront(nil)
        }
    }

    private func cancelPendingPresentation() {
        pendingPresentationToken = UUID()
        if let activationObserver {
            NotificationCenter.default.removeObserver(activationObserver)
            self.activationObserver = nil
        }
    }

    /// Transfers `.accessory` restoration ownership to `OnboardingWindowController` when
    /// transitioning directly from Settings into an interactive tutorial, preventing a
    /// `.regular -> .accessory -> .regular` deactivation bounce that drops windows behind other apps.
    func consumeAccessoryRestorationFlagForHandoff() -> Bool {
        let inherited = wasAccessory
        wasAccessory = false
        return inherited
    }

    private static func resolveTargetScreen(appState: AppState) -> NSScreen? {
        if let timelineScreen = appState.panelController?.visibleScreen {
            return timelineScreen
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

    private func ensureWindow(_ window: NSWindow, on targetScreen: NSScreen, forceDisplay: Bool) {
        let currentCenter = NSPoint(x: window.frame.midX, y: window.frame.midY)
        let currentScreen = NSScreen.screens.first(where: { $0.frame.contains(currentCenter) })
        let visible = targetScreen.visibleFrame

        // Keep the user's position on the target screen if the window already sits inside it.
        if currentScreen === targetScreen && visible.intersects(window.frame) {
            return
        }

        let minFrameSize = window.frameRect(
            forContentRect: NSRect(origin: .zero, size: window.contentMinSize)
        ).size
        let maxW = max(minFrameSize.width, visible.width - 32)
        let maxH = max(minFrameSize.height, visible.height - 32)
        let width = min(max(window.frame.width, minFrameSize.width), maxW)
        let height = min(max(window.frame.height, minFrameSize.height), maxH)
        let origin = NSPoint(
            x: visible.midX - width / 2,
            y: visible.midY - height / 2
        )
        window.setFrame(
            NSRect(origin: origin, size: NSSize(width: width, height: height)),
            display: forceDisplay
        )
    }

    func close() {
        cancelPendingPresentation()
        window?.close()
    }

    private func makeWindow(appState: AppState) -> NSWindow {
        let root = SettingsView(appState: appState)
        let hosting = SettingsHostingController(rootView: root)
        // Let NSWindow + contentMinSize own window geometry instead of post-mount
        // SwiftUI intrinsicContentSize updates twitching the window edges on open.
        hosting.sizingOptions = []
        let initialSize = NSSize(width: 840, height: 620)
        hosting.view.frame = NSRect(origin: .zero, size: initialSize)

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: initialSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = L10n.tr("settings.windowTitle", default: "Paste It Settings")
        // Disable `.documentWindow` spring scale overshoot (which scales 750->762->760 across
        // fractional Retina subpixels and shimmers the concentric window + Liquid Glass rims).
        window.animationBehavior = .none
        // Keep a real titlebar toolbar even though settings has no sidebar toggle.
        // Without it, the full-height system sidebar starts below the titlebar.
        let toolbar = NSToolbar(identifier: "PasteItSettingsToolbar")
        toolbar.allowsUserCustomization = false
        toolbar.displayMode = .iconOnly
        window.toolbar = toolbar
        window.toolbarStyle = .unified
        window.contentViewController = hosting
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.contentMinSize = NSSize(width: 760, height: 540)
        window.center()
        window.setFrameAutosaveName("PasteItSettings")
        hosting.prepareInitialLayout()
        return window
    }

    func windowWillClose(_ notification: Notification) {
        cancelPendingPresentation()
        guard wasAccessory else { return }
        if OnboardingWindowController.shared.isVisible { return }
        NSApp.setActivationPolicy(.accessory)
    }
}

/// Removing SwiftUI's toggle alone still allows AppKit to collapse or narrow a sidebar.
/// SwiftUI mounts `NSSplitView` inside `NSHostingController.view.subviews` rather than
/// registering `NSSplitViewController` in `NSHostingController.children`, so inspect both
/// hierarchies and apply a one-way minimum floor without fighting Liquid Glass inset margins.
@MainActor
private final class SettingsHostingController: NSHostingController<SettingsView> {
    private var isConfiguringSidebar = false

    func prepareInitialLayout() {
        view.needsLayout = true
        view.layoutSubtreeIfNeeded()
        configureSidebarSplitViews()
        view.layoutSubtreeIfNeeded()
    }

    override func viewDidLayout() {
        super.viewDidLayout()
        configureSidebarSplitViews()
    }

    private func configureSidebarSplitViews() {
        guard !isConfiguringSidebar else { return }
        isConfiguringSidebar = true
        defer { isConfiguringSidebar = false }

        configureSplitControllers(in: self)
        configureSplitViews(in: view)
    }

    private func configureSplitControllers(in controller: NSViewController) {
        if let split = controller as? NSSplitViewController {
            applySidebarThickness(to: split)
        }
        for child in controller.children {
            configureSplitControllers(in: child)
        }
    }

    private func configureSplitViews(in rootView: NSView) {
        if let splitView = rootView as? NSSplitView, splitView.isVertical {
            if let splitController = (splitView.delegate as? NSSplitViewController)
                ?? Self.findSplitViewController(from: splitView) {
                applySidebarThickness(to: splitController)
            }
            if splitView.arrangedSubviews.count >= 2,
               let leadingPane = splitView.arrangedSubviews.first,
               leadingPane.frame.width > 0,
               leadingPane.frame.width < SettingsView.sidebarWidth - 1.5 {
                splitView.setPosition(SettingsView.sidebarWidth, ofDividerAt: 0)
            }
        }
        for subview in rootView.subviews {
            configureSplitViews(in: subview)
        }
    }

    private func applySidebarThickness(to splitController: NSSplitViewController) {
        for item in splitController.splitViewItems where item.behavior == .sidebar {
            if !item.allowsFullHeightLayout { item.allowsFullHeightLayout = true }
            if item.minimumThickness != SettingsView.sidebarWidth {
                item.minimumThickness = SettingsView.sidebarWidth
            }
            if item.maximumThickness != SettingsView.sidebarWidth {
                item.maximumThickness = SettingsView.sidebarWidth
            }
            if item.canCollapse { item.canCollapse = false }
            if item.canCollapseFromWindowResize { item.canCollapseFromWindowResize = false }
            if item.isCollapsed { item.isCollapsed = false }
        }
    }

    private static func findSplitViewController(from view: NSView) -> NSSplitViewController? {
        var responder: NSResponder? = view.nextResponder
        while let current = responder {
            if let splitController = current as? NSSplitViewController {
                return splitController
            }
            responder = current.nextResponder
        }
        return nil
    }
}
