import AppKit
import Carbon.HIToolbox
import PasteItCore
import SwiftUI

/// Represents a single visual keycap inside a live-monitored shortcut chord.
enum ShortcutKeyPart: Hashable {
    case modifier(HotKeyModifiers)
    case keyCode(UInt16, label: String)
    case digitRange

    var symbol: String {
        switch self {
        case .modifier(let mod):
            return mod.displaySymbols.first ?? ""
        case .keyCode(_, let label):
            return label
        case .digitRange:
            return "1–9"
        }
    }

    var isModifier: Bool {
        if case .modifier = self { return true }
        return false
    }
}

@MainActor
extension HotKeyBinding {
    /// Visual keycap parts ordered per Apple HIG (`⌃⌥⇧⌘` + key).
    var liveKeyParts: [ShortcutKeyPart] {
        let orderedModifiers: [HotKeyModifiers] = [.control, .option, .shift, .command]
        var parts = orderedModifiers
            .filter { modifiers.contains($0) }
            .map { ShortcutKeyPart.modifier($0) }
        let normalized = SettingsKeycapMonitor.normalizeKeyCode(keyCode)
        let label = keyLabel(layoutTranslator: HotKeyBinding.translateKeyCodeWithCurrentLayout)
        parts.append(.keyCode(normalized, label: label))
        return parts
    }
}

/// Drives live tactile keycap depression and chord-completion highlights in Settings.
/// Active only while `SettingsView` is visible.
@MainActor
final class SettingsKeycapMonitor: ObservableObject {
    static let shared = SettingsKeycapMonitor()

    private static let builtInChords: [HotKeyBinding] = [
        HotKeyBinding(keyCode: UInt16(kVK_ANSI_T), modifiers: [.shift, .command]),
        HotKeyBinding(keyCode: UInt16(kVK_Return), modifiers: [.shift]),
        HotKeyBinding(keyCode: UInt16(kVK_Space), modifiers: []),
        HotKeyBinding(keyCode: UInt16(kVK_ANSI_E), modifiers: [.command]),
        HotKeyBinding(keyCode: UInt16(kVK_ANSI_F), modifiers: [.command]),
        HotKeyBinding(keyCode: UInt16(kVK_ANSI_Z), modifiers: [.command])
    ]

    private static let digitKeyCodes: Set<UInt16> = [
        UInt16(kVK_ANSI_1),
        UInt16(kVK_ANSI_2),
        UInt16(kVK_ANSI_3),
        UInt16(kVK_ANSI_4),
        UInt16(kVK_ANSI_5),
        UInt16(kVK_ANSI_6),
        UInt16(kVK_ANSI_7),
        UInt16(kVK_ANSI_8),
        UInt16(kVK_ANSI_9)
    ]

    private static let navigationAndControlKeyCodes: Set<UInt16> = [
        UInt16(kVK_Space),
        UInt16(kVK_Return),
        UInt16(kVK_Tab),
        UInt16(kVK_Escape),
        UInt16(kVK_LeftArrow),
        UInt16(kVK_RightArrow),
        UInt16(kVK_UpArrow),
        UInt16(kVK_DownArrow)
    ]

    @Published private(set) var pressedModifiers: HotKeyModifiers = []
    @Published private(set) var pressedKeyCodes: Set<UInt16> = []
    @Published private(set) var completedBindings: Set<HotKeyBinding> = []
    @Published private(set) var completedDigitRange: Bool = false

    /// Active global shortcut bindings synced from `AppSettings` so custom chords flash on completion.
    var watchedBindings: [HotKeyBinding] = []

    var isRecordingSuspended: Bool = false {
        didSet {
            guard isRecordingSuspended != oldValue else { return }
            if isRecordingSuspended {
                cancelTransientTasks()
                pressedModifiers = []
                pressedKeyCodes.removeAll()
                completedBindings.removeAll()
                completedDigitRange = false
            } else if isMonitoring {
                syncCurrentModifiers(NSEvent.modifierFlags)
            }
        }
    }

    private var localMonitor: Any?
    private var globalMonitor: Any?
    private var resignObserver: NSObjectProtocol?
    private var activeConsumers = 0
    private var bindingResetTasks: [HotKeyBinding: Task<Void, Never>] = [:]
    private var digitRangeResetTask: Task<Void, Never>?
    private var keyPulseTasks: [UInt16: Task<Void, Never>] = [:]

    private init() {}

    static func normalizeKeyCode(_ keyCode: UInt16) -> UInt16 {
        if Int(keyCode) == kVK_ANSI_KeypadEnter {
            return UInt16(kVK_Return)
        }
        return keyCode
    }

    static func normalizedBinding(_ binding: HotKeyBinding) -> HotKeyBinding {
        HotKeyBinding(keyCode: normalizeKeyCode(binding.keyCode), modifiers: binding.modifiers)
    }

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

    /// Called by `HotkeyManager` when Carbon intercepts any global hotkey
    /// whose key `keyDown` would otherwise be consumed before `NSEvent` monitors see it.
    func pulseTriggeredBinding(_ binding: HotKeyBinding) {
        guard isMonitoring, !isRecordingSuspended else { return }
        let normalized = Self.normalizedBinding(binding)
        pulseTransientKey(normalized.keyCode)
        flashCompletedBinding(normalized)
    }

    func visualState(
        for part: ShortcutKeyPart,
        binding: HotKeyBinding?,
        isDigitRangeChord: Bool = false,
        isMousePressed: Bool
    ) -> KeycapVisualState {
        if isMousePressed {
            return .pressed
        }
        if let binding, completedBindings.contains(Self.normalizedBinding(binding)) {
            return .completed
        }
        if isDigitRangeChord, completedDigitRange {
            return .completed
        }
        switch part {
        case .modifier(let mod):
            return pressedModifiers.contains(mod) ? .pressed : .idle
        case .keyCode(let code, _):
            return pressedKeyCodes.contains(Self.normalizeKeyCode(code)) ? .pressed : .idle
        case .digitRange:
            return pressedKeyCodes.isDisjoint(with: Self.digitKeyCodes) ? .idle : .pressed
        }
    }

    func visualState(
        for token: InteractiveKeyToken,
        in chord: [InteractiveKeyToken],
        isMousePressed: Bool
    ) -> KeycapVisualState {
        if isMousePressed {
            return .pressed
        }
        if let binding = Self.binding(for: chord), completedBindings.contains(binding) {
            return .completed
        }
        if let modifier = Self.modifier(for: token) {
            return pressedModifiers.contains(modifier) ? .pressed : .idle
        }
        if let keyCode = Self.keyCode(for: token) {
            return pressedKeyCodes.contains(Self.normalizeKeyCode(keyCode)) ? .pressed : .idle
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
        cancelTransientTasks()
        pressedModifiers = []
        pressedKeyCodes.removeAll()
        completedBindings.removeAll()
        completedDigitRange = false
    }

    private func cancelTransientTasks() {
        for (_, task) in bindingResetTasks { task.cancel() }
        for (_, task) in keyPulseTasks { task.cancel() }
        digitRangeResetTask?.cancel()
        bindingResetTasks.removeAll()
        keyPulseTasks.removeAll()
        digitRangeResetTask = nil
    }

    // MARK: - Event Handling

    private func handle(_ event: NSEvent, isLocal: Bool) -> NSEvent? {
        if isRecordingSuspended {
            return event
        }
        switch event.type {
        case .flagsChanged:
            syncCurrentModifiers(event.modifierFlags)
            return event

        case .keyDown:
            syncCurrentModifiers(event.modifierFlags)
            guard HotKeyValidator.isSupportedKeyCode(event.keyCode) else {
                return event
            }
            let normalized = Self.normalizeKeyCode(event.keyCode)
            if !event.isARepeat {
                keyPulseTasks[normalized]?.cancel()
                keyPulseTasks[normalized] = nil
                pressedKeyCodes.insert(normalized)
                checkChordCompletions(for: normalized)

                // Command/Control combos on macOS occasionally omit the letter's keyUp
                // if a menu/system action handles it; schedule a safety check when modifiers lift.
                if pressedModifiers.contains(.command) || pressedModifiers.contains(.control) {
                    scheduleSafetyReleaseIfModifiersLifted(for: normalized)
                }
            }

            if isLocal, shouldConsumeLocalKeyDown(event: event, keyCode: normalized) {
                return nil
            }
            return event

        case .keyUp:
            syncCurrentModifiers(event.modifierFlags)
            let normalized = Self.normalizeKeyCode(event.keyCode)
            keyPulseTasks[normalized]?.cancel()
            keyPulseTasks[normalized] = nil
            pressedKeyCodes.remove(normalized)
            return event

        default:
            return event
        }
    }

    private func shouldConsumeLocalKeyDown(event: NSEvent, keyCode: UInt16) -> Bool {
        guard let keyWindow = NSApp.keyWindow,
              !(keyWindow.firstResponder is NSText) else {
            return false
        }

        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

        // Make ⇧⌘T work directly inside Settings (toggles Pause Capture without system beep).
        if Int(keyCode) == kVK_ANSI_T,
           flags.contains(.command),
           flags.contains(.shift),
           !flags.contains(.control),
           !flags.contains(.option) {
            if !event.isARepeat {
                AppRuntime.shared.togglePauseCaptureAction()
            }
            return true
        }

        // Suppress macOS unhandled-key beep for bare test taps matching watched global keys or T,
        // while never consuming navigation/editing keys or events inside controls/outlines/tables.
        if flags.isEmpty,
           !(keyWindow.firstResponder is NSOutlineView),
           !(keyWindow.firstResponder is NSTableView),
           !(keyWindow.firstResponder is NSControl),
           !Self.navigationAndControlKeyCodes.contains(keyCode) {
            if Int(keyCode) == kVK_ANSI_T {
                return true
            }
            if watchedBindings.contains(where: { Self.normalizeKeyCode($0.keyCode) == keyCode }) {
                return true
            }
        }

        return false
    }

    private func syncCurrentModifiers(_ rawFlags: NSEvent.ModifierFlags) {
        let hadCommandOrControl = pressedModifiers.contains(.command) || pressedModifiers.contains(.control)
        pressedModifiers = HotKeyModifiers(eventModifierFlags: rawFlags)
        let hasCommandOrControl = pressedModifiers.contains(.command) || pressedModifiers.contains(.control)

        // Releasing ⌘ or ⌃ while a key was held can swallow keyUp in AppKit; clear stale keys.
        if hadCommandOrControl && !hasCommandOrControl {
            clearNonModifierKeys()
        }
    }

    private func clearNonModifierKeys() {
        for keyCode in Array(pressedKeyCodes) where keyPulseTasks[keyCode] == nil {
            pressedKeyCodes.remove(keyCode)
        }
    }

    private func pulseTransientKey(_ keyCode: UInt16) {
        let normalized = Self.normalizeKeyCode(keyCode)
        keyPulseTasks[normalized]?.cancel()
        pressedKeyCodes.insert(normalized)
        keyPulseTasks[normalized] = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(220))
            guard !Task.isCancelled, let self else { return }
            self.keyPulseTasks[normalized] = nil
            self.pressedKeyCodes.remove(normalized)
            self.syncCurrentModifiers(NSEvent.modifierFlags)
        }
    }

    private func scheduleSafetyReleaseIfModifiersLifted(for keyCode: UInt16) {
        let normalized = Self.normalizeKeyCode(keyCode)
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(450))
            guard let self else { return }
            let mods = HotKeyModifiers(eventModifierFlags: NSEvent.modifierFlags)
            if !mods.contains(.command) && !mods.contains(.control),
               self.keyPulseTasks[normalized] == nil {
                self.pressedKeyCodes.remove(normalized)
            }
        }
    }

    private func checkChordCompletions(for keyCode: UInt16) {
        let candidate = HotKeyBinding(keyCode: keyCode, modifiers: pressedModifiers)
        let candidates = watchedBindings.map(Self.normalizedBinding) + Self.builtInChords
        if candidates.contains(candidate) {
            flashCompletedBinding(candidate)
        }
        if pressedModifiers == [.command], Self.digitKeyCodes.contains(keyCode) {
            flashCompletedDigitRange()
        }
    }

    private func flashCompletedBinding(_ binding: HotKeyBinding) {
        let normalized = Self.normalizedBinding(binding)
        bindingResetTasks[normalized]?.cancel()
        completedBindings.insert(normalized)
        bindingResetTasks[normalized] = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(480))
            guard !Task.isCancelled, let self else { return }
            self.completedBindings.remove(normalized)
            self.bindingResetTasks[normalized] = nil
            self.syncCurrentModifiers(NSEvent.modifierFlags)
        }
    }

    private func flashCompletedDigitRange() {
        digitRangeResetTask?.cancel()
        completedDigitRange = true
        digitRangeResetTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(480))
            guard !Task.isCancelled, let self else { return }
            self.completedDigitRange = false
            self.digitRangeResetTask = nil
            self.syncCurrentModifiers(NSEvent.modifierFlags)
        }
    }

    // MARK: - InteractiveKeyToken Compatibility

    private static func modifier(for token: InteractiveKeyToken) -> HotKeyModifiers? {
        switch token {
        case .command: return .command
        case .shift: return .shift
        case .control: return .control
        case .option: return .option
        default: return nil
        }
    }

    private static func keyCode(for token: InteractiveKeyToken) -> UInt16? {
        switch token {
        case .c: return UInt16(kVK_ANSI_C)
        case .v: return UInt16(kVK_ANSI_V)
        case .t: return UInt16(kVK_ANSI_T)
        case .e: return UInt16(kVK_ANSI_E)
        case .space: return UInt16(kVK_Space)
        case .returnKey: return UInt16(kVK_Return)
        default: return nil
        }
    }

    private static func binding(for chord: [InteractiveKeyToken]) -> HotKeyBinding? {
        var modifiers: HotKeyModifiers = []
        var keyCode: UInt16?
        for token in chord {
            if let mod = modifier(for: token) {
                modifiers.insert(mod)
            } else if let code = self.keyCode(for: token) {
                keyCode = code
            } else {
                return nil
            }
        }
        guard let keyCode else { return nil }
        return normalizedBinding(HotKeyBinding(keyCode: keyCode, modifiers: modifiers))
    }
}
