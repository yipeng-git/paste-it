import AppKit
import Carbon
import PasteItCore

/// Tracks live modifier and key presses inside Paste It while onboarding is active.
/// Uses `NSEvent.addLocalMonitorForEvents`, so it works without Accessibility or Input Monitoring.
@MainActor
final class OnboardingKeyEventMonitor {
    private var localMonitor: Any?
    private var resignObserver: NSObjectProtocol?

    var onModifiersChanged: ((Bool, Bool, Bool, Bool) -> Void)?
    var onKeyDown: ((InteractiveKeyToken) -> Void)?
    var onKeyUp: ((InteractiveKeyToken) -> Void)?
    var onClearKeys: (() -> Void)?

    /// Optional handler for ⌘C when the user is on Step 1 (returns true to consume the event and avoid system beep).
    var onCommandCTriggered: (() -> Bool)?

    func start() {
        stop()

        let mask: NSEvent.EventTypeMask = [.flagsChanged, .keyDown, .keyUp]
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self] event in
            guard let self else { return event }
            return self.handle(event)
        }

        resignObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didResignActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.onClearKeys?()
            }
        }
    }

    func stop() {
        if let localMonitor {
            NSEvent.removeMonitor(localMonitor)
            self.localMonitor = nil
        }
        if let resignObserver {
            NotificationCenter.default.removeObserver(resignObserver)
            self.resignObserver = nil
        }
    }

    private func handle(_ event: NSEvent) -> NSEvent? {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

        switch event.type {
        case .flagsChanged:
            onModifiersChanged?(
                flags.contains(.command),
                flags.contains(.shift),
                flags.contains(.control),
                flags.contains(.option)
            )
            return event

        case .keyDown:
            if let token = token(for: event.keyCode) {
                onKeyDown?(token)
                if token == .c,
                   flags.contains(.command),
                   !flags.contains(.shift),
                   !flags.contains(.control),
                   !flags.contains(.option),
                   onCommandCTriggered?() == true {
                    return nil
                }
            }
            return event

        case .keyUp:
            if let token = token(for: event.keyCode) {
                onKeyUp?(token)
            }
            return event

        default:
            return event
        }
    }

    private func token(for keyCode: UInt16) -> InteractiveKeyToken? {
        switch Int(keyCode) {
        case kVK_ANSI_C:
            return .c
        case kVK_ANSI_V:
            return .v
        case kVK_Return, kVK_ANSI_KeypadEnter:
            return .returnKey
        default:
            return nil
        }
    }
}
