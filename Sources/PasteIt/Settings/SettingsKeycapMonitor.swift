import AppKit
import Carbon
import PasteItCore
import SwiftUI

/// Drives live tactile keycap depression and chord-completion highlights in Settings.
/// Active only while `SettingsView` is visible.
@MainActor
final class SettingsKeycapMonitor: ObservableObject {
    static let shared = SettingsKeycapMonitor()

    private static let knownChords: [[InteractiveKeyToken]] = [
        [.shift, .command, .v],
        [.shift, .command, .c],
        [.control, .command, .v],
        [.shift, .command, .t]
    ]

    @Published private(set) var pressedTokens: Set<InteractiveKeyToken> = []
    @Published private(set) var completedChords: Set<[InteractiveKeyToken]> = []

    private var localMonitor: Any?
    private var globalMonitor: Any?
    private var resignObserver: NSObjectProtocol?
    private var activeConsumers = 0
    private var chordResetTasks: [[InteractiveKeyToken]: Task<Void, Never>] = [:]
    private var keyPulseTasks: [InteractiveKeyToken: Task<Void, Never>] = [:]

    private init() {}

    var isMonitoring: Bool {
        activeConsumers > 0
    }

    func retainMonitoring() {
        activeConsumers += 1
        if activeConsumers == 1 {
            startMonitors()
        }
    }

    func releaseMonitoring() {
        activeConsumers = max(0, activeConsumers - 1)
        if activeConsumers == 0 {
            stopMonitors()
        }
    }

    /// Called by `HotkeyManager` when Carbon intercepts a global hotkey (`⇧⌘V`, `⇧⌘C`, `⌃⌘V`)
    /// whose letter `keyDown` would otherwise be consumed before `NSEvent` monitors see it.
    func pulseTriggeredChord(_ chord: [InteractiveKeyToken]) {
        guard isMonitoring else { return }

        for token in chord where !token.isModifier {
            pulseTransientKey(token)
        }
        flashCompletedChord(chord)
    }

    func visualState(
        for token: InteractiveKeyToken,
        in chord: [InteractiveKeyToken],
        isMousePressed: Bool
    ) -> KeycapVisualState {
        if isMousePressed {
            return .pressed
        }
        if completedChords.contains(chord) {
            return .completed
        }
        if pressedTokens.contains(token) {
            return .pressed
        }
        return .idle
    }

    // MARK: - Monitor Lifecycle

    private func startMonitors() {
        stopMonitors()
        syncCurrentModifiers(NSEvent.modifierFlags)

        let mask: NSEvent.EventTypeMask = [.flagsChanged, .keyDown, .keyUp]

        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: mask) { [weak self] event in
            Task { @MainActor in
                _ = self?.handle(event, isLocal: false)
            }
        }

        localMonitor = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self] event in
            guard let self else { return event }
            return self.handle(event, isLocal: true)
        }

        resignObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didResignActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.syncCurrentModifiers(NSEvent.modifierFlags)
                self?.clearNonModifierKeys()
            }
        }
    }

    private func stopMonitors() {
        if let localMonitor {
            NSEvent.removeMonitor(localMonitor)
            self.localMonitor = nil
        }
        if let globalMonitor {
            NSEvent.removeMonitor(globalMonitor)
            self.globalMonitor = nil
        }
        if let resignObserver {
            NotificationCenter.default.removeObserver(resignObserver)
            self.resignObserver = nil
        }
        for (_, task) in chordResetTasks { task.cancel() }
        for (_, task) in keyPulseTasks { task.cancel() }
        chordResetTasks.removeAll()
        keyPulseTasks.removeAll()
        pressedTokens.removeAll()
        completedChords.removeAll()
    }

    // MARK: - Event Handling

    private func handle(_ event: NSEvent, isLocal: Bool) -> NSEvent? {
        switch event.type {
        case .flagsChanged:
            syncCurrentModifiers(event.modifierFlags)
            return event

        case .keyDown:
            syncCurrentModifiers(event.modifierFlags)
            guard let token = Self.token(for: event.keyCode) else {
                return event
            }
            if !event.isARepeat {
                keyPulseTasks[token]?.cancel()
                keyPulseTasks[token] = nil
                pressedTokens.insert(token)
                checkChordCompletions()

                // Command/Control combos on macOS occasionally omit the letter's keyUp
                // if a menu/system action handles it; schedule a safety check when modifiers lift.
                if pressedTokens.contains(.command) || pressedTokens.contains(.control) {
                    scheduleSafetyReleaseIfModifiersLifted(for: token)
                }
            }

            if isLocal, shouldConsumeLocalKeyDown(event: event, token: token) {
                return nil
            }
            return event

        case .keyUp:
            syncCurrentModifiers(event.modifierFlags)
            if let token = Self.token(for: event.keyCode) {
                keyPulseTasks[token]?.cancel()
                keyPulseTasks[token] = nil
                pressedTokens.remove(token)
            }
            return event

        default:
            return event
        }
    }

    private func shouldConsumeLocalKeyDown(event: NSEvent, token: InteractiveKeyToken) -> Bool {
        guard let keyWindow = NSApp.keyWindow,
              !(keyWindow.firstResponder is NSText) else {
            return false
        }

        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

        // Make ⇧⌘T work directly inside Settings (toggles Pause Capture without system beep).
        if token == .t,
           flags.contains(.command),
           flags.contains(.shift),
           !flags.contains(.control),
           !flags.contains(.option) {
            if !event.isARepeat {
                AppRuntime.shared.togglePauseCaptureAction()
            }
            return true
        }

        // Suppress macOS unhandled-key beep if the user taps bare C / V / T in Settings to test keycaps,
        // unless focus is inside an outline/table (e.g., sidebar type-select).
        if flags.isEmpty,
           !(keyWindow.firstResponder is NSOutlineView),
           !(keyWindow.firstResponder is NSTableView),
           (token == .c || token == .v || token == .t) {
            return true
        }

        return false
    }

    private func syncCurrentModifiers(_ rawFlags: NSEvent.ModifierFlags) {
        let flags = rawFlags.intersection(.deviceIndependentFlagsMask)
        let hadCommandOrControl = pressedTokens.contains(.command) || pressedTokens.contains(.control)

        setModifier(.command, active: flags.contains(.command))
        setModifier(.shift, active: flags.contains(.shift))
        setModifier(.control, active: flags.contains(.control))
        setModifier(.option, active: flags.contains(.option))

        let hasCommandOrControl = pressedTokens.contains(.command) || pressedTokens.contains(.control)
        // Releasing ⌘ or ⌃ while C/V/T was held can swallow keyUp in AppKit; clear stale letters.
        if hadCommandOrControl && !hasCommandOrControl {
            clearNonModifierKeys()
        }
    }

    private func setModifier(_ token: InteractiveKeyToken, active: Bool) {
        if active {
            pressedTokens.insert(token)
        } else {
            pressedTokens.remove(token)
        }
    }

    private func clearNonModifierKeys() {
        for token in InteractiveKeyToken.allCases where !token.isModifier {
            if keyPulseTasks[token] == nil {
                pressedTokens.remove(token)
            }
        }
    }

    private func pulseTransientKey(_ token: InteractiveKeyToken) {
        keyPulseTasks[token]?.cancel()
        pressedTokens.insert(token)
        keyPulseTasks[token] = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(220))
            guard !Task.isCancelled, let self else { return }
            self.keyPulseTasks[token] = nil
            self.pressedTokens.remove(token)
            self.syncCurrentModifiers(NSEvent.modifierFlags)
        }
    }

    private func scheduleSafetyReleaseIfModifiersLifted(for token: InteractiveKeyToken) {
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(450))
            guard let self else { return }
            let flags = NSEvent.modifierFlags.intersection(.deviceIndependentFlagsMask)
            if !flags.contains(.command) && !flags.contains(.control) {
                if self.keyPulseTasks[token] == nil {
                    self.pressedTokens.remove(token)
                }
            }
        }
    }

    private func checkChordCompletions() {
        for chord in Self.knownChords {
            let required = Set(chord)
            let activeModifiers = pressedTokens.filter(\.isModifier)
            let requiredModifiers = required.filter(\.isModifier)
            if required.isSubset(of: pressedTokens), activeModifiers == requiredModifiers {
                flashCompletedChord(chord)
            }
        }
    }

    private func flashCompletedChord(_ chord: [InteractiveKeyToken]) {
        chordResetTasks[chord]?.cancel()
        completedChords.insert(chord)
        chordResetTasks[chord] = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(480))
            guard !Task.isCancelled, let self else { return }
            self.completedChords.remove(chord)
            self.chordResetTasks[chord] = nil
            self.syncCurrentModifiers(NSEvent.modifierFlags)
        }
    }

    private static func token(for keyCode: UInt16) -> InteractiveKeyToken? {
        switch Int(keyCode) {
        case kVK_ANSI_C:
            return .c
        case kVK_ANSI_V:
            return .v
        case kVK_ANSI_T:
            return .t
        case kVK_Return, kVK_ANSI_KeypadEnter:
            return .returnKey
        default:
            return nil
        }
    }
}
