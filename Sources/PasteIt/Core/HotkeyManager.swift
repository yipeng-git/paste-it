import AppKit
import Carbon
import Foundation
import PasteItCore

enum HotKeyUpdateResult: Equatable {
    case updated(HotKeyBinding)
    case validationFailed(HotKeyValidationError)
    case registrationFailed(restored: HotKeyBinding)
}

/// Registers system-wide hotkeys via Carbon, which is more reliable than
/// `NSEvent.addGlobalMonitorForEvents` for menu-bar apps (especially unsigned
/// debug builds launched from Terminal / Xcode).
@MainActor
final class HotkeyManager: ObservableObject {
    typealias CustomRegistrar = (GlobalHotKeyAction, HotKeyBinding) -> Bool

    private let settings: AppSettings
    private let showTimeline: () -> Void
    private let togglePasteStack: () -> Void
    private let pastePlain: () -> Bool
    private let editSelected: () -> Bool
    private let customRegistrar: CustomRegistrar?
    var openSettings: (() -> Void)?
    var onBindingTriggered: ((HotKeyBinding) -> Void)?

    private var eventHandler: EventHandlerRef?
    private var hotKeyRefs: [GlobalHotKeyAction: EventHotKeyRef] = [:]
    private var registeredActions: Set<GlobalHotKeyAction> = []
    private(set) var activeBindings: [GlobalHotKeyAction: HotKeyBinding]
    private(set) var isRecordingSuspended = false
    @Published private(set) var failedActions: Set<GlobalHotKeyAction> = []

    private var localMonitor: Any?

    var didRegisterShowTimelineHotKey: Bool {
        registeredActions.contains(.showTimeline)
    }

    init(
        settings: AppSettings,
        showTimeline: @escaping () -> Void,
        togglePasteStack: @escaping () -> Void,
        pastePlain: @escaping () -> Bool,
        editSelected: @escaping () -> Bool,
        customRegistrar: CustomRegistrar? = nil
    ) {
        self.settings = settings
        self.showTimeline = showTimeline
        self.togglePasteStack = togglePasteStack
        self.pastePlain = pastePlain
        self.editSelected = editSelected
        self.customRegistrar = customRegistrar
        self.activeBindings = settings.allHotKeyBindings
    }

    func binding(for action: GlobalHotKeyAction) -> HotKeyBinding {
        activeBindings[action] ?? settings.hotKeyBinding(for: action)
    }

    func start() {
        stop()
        activeBindings = settings.allHotKeyBindings
        if customRegistrar == nil {
            installCarbonEventHandler()
        }
        registerAllActiveBindings()
        installLocalMonitor()
    }

    func stop() {
        unregisterAllHotKeys()
        if let eventHandler {
            RemoveEventHandler(eventHandler)
        }
        eventHandler = nil

        if let localMonitor {
            NSEvent.removeMonitor(localMonitor)
        }
        localMonitor = nil
        isRecordingSuspended = false
        SettingsKeycapMonitor.shared.isRecordingSuspended = false
    }

    func setRecordingSuspended(_ suspended: Bool) {
        guard isRecordingSuspended != suspended else { return }
        isRecordingSuspended = suspended
        SettingsKeycapMonitor.shared.isRecordingSuspended = suspended
        if suspended {
            unregisterAllHotKeys()
        } else {
            registerAllActiveBindings()
        }
    }

    @discardableResult
    func updateBinding(_ newBinding: HotKeyBinding, for action: GlobalHotKeyAction) -> HotKeyUpdateResult {
        if let validationError = HotKeyValidator.validate(newBinding, for: action, existing: activeBindings) {
            return .validationFailed(validationError)
        }
        let previous = binding(for: action)
        if newBinding == previous, (isRecordingSuspended || registeredActions.contains(action)) {
            return .updated(newBinding)
        }

        unregisterHotKey(for: action)
        if registerHotKey(for: action, binding: newBinding) {
            activeBindings[action] = newBinding
            settings.setHotKeyBinding(newBinding, for: action)
            failedActions.remove(action)
            if isRecordingSuspended {
                unregisterHotKey(for: action)
            }
            return .updated(newBinding)
        }

        // Atomic rollback: restore previous binding in system registration and keep stored settings untouched.
        activeBindings[action] = previous
        if !isRecordingSuspended {
            let restoredOK = registerHotKey(for: action, binding: previous)
            if restoredOK {
                failedActions.remove(action)
            } else {
                failedActions.insert(action)
            }
        }
        return .registrationFailed(restored: previous)
    }

    @discardableResult
    func resetBinding(for action: GlobalHotKeyAction) -> HotKeyUpdateResult {
        updateBinding(action.defaultBinding, for: action)
    }

    @discardableResult
    func resetAllBindings() -> [GlobalHotKeyAction: HotKeyUpdateResult] {
        let previousAll = activeBindings
        var results: [GlobalHotKeyAction: HotKeyUpdateResult] = [:]

        // Unregister everything first so swapped defaults (e.g. ⇧⌘C ↔ ⇧⌘V) don't self-conflict.
        unregisterAllHotKeys()
        var nextFailed: Set<GlobalHotKeyAction> = []

        for action in GlobalHotKeyAction.allCases {
            let defaultBinding = action.defaultBinding
            let previous = previousAll[action] ?? defaultBinding
            if registerHotKey(for: action, binding: defaultBinding) {
                activeBindings[action] = defaultBinding
                settings.setHotKeyBinding(defaultBinding, for: action)
                results[action] = .updated(defaultBinding)
                if isRecordingSuspended {
                    unregisterHotKey(for: action)
                }
            } else {
                activeBindings[action] = previous
                if !isRecordingSuspended, !registerHotKey(for: action, binding: previous) {
                    nextFailed.insert(action)
                }
                results[action] = .registrationFailed(restored: previous)
            }
        }
        failedActions = isRecordingSuspended ? [] : nextFailed
        return results
    }

    // MARK: - Carbon Event Registration

    private func installCarbonEventHandler() {
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let userData = Unmanaged.passUnretained(self).toOpaque()
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { _, event, userData -> OSStatus in
                guard let userData, let event else {
                    return OSStatus(eventNotHandledErr)
                }
                let manager = Unmanaged<HotkeyManager>.fromOpaque(userData).takeUnretainedValue()
                return manager.handleCarbonEvent(event)
            },
            1,
            &eventType,
            userData,
            &eventHandler
        )

        if status != noErr {
            NSLog("PasteIt: failed to install hotkey handler (\(status))")
        }
    }

    private func registerAllActiveBindings() {
        var nextFailed: Set<GlobalHotKeyAction> = []
        for action in GlobalHotKeyAction.allCases {
            let current = binding(for: action)
            unregisterHotKey(for: action)
            if !registerHotKey(for: action, binding: current) {
                nextFailed.insert(action)
            }
        }
        failedActions = nextFailed
    }

    private func registerHotKey(for action: GlobalHotKeyAction, binding: HotKeyBinding) -> Bool {
        if let customRegistrar {
            let ok = customRegistrar(action, binding)
            if ok {
                registeredActions.insert(action)
            } else {
                registeredActions.remove(action)
            }
            return ok
        }

        var hotKeyRef: EventHotKeyRef?
        let hotKeyID = EventHotKeyID(signature: fourCharCode("pasc"), id: action.carbonID)
        let status = RegisterEventHotKey(
            UInt32(binding.keyCode),
            binding.modifiers.carbonModifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        guard status == noErr, let hotKeyRef else {
            NSLog("PasteIt: failed to register hotkey \(action.rawValue) (\(status))")
            registeredActions.remove(action)
            return false
        }
        hotKeyRefs[action] = hotKeyRef
        registeredActions.insert(action)
        return true
    }

    private func unregisterHotKey(for action: GlobalHotKeyAction) {
        if let ref = hotKeyRefs.removeValue(forKey: action) {
            UnregisterEventHotKey(ref)
        }
        registeredActions.remove(action)
    }

    private func unregisterAllHotKeys() {
        for (_, ref) in hotKeyRefs {
            UnregisterEventHotKey(ref)
        }
        hotKeyRefs.removeAll()
        registeredActions.removeAll()
    }

    nonisolated private func handleCarbonEvent(_ event: EventRef) -> OSStatus {
        var hotKeyID = EventHotKeyID()
        let status = GetEventParameter(
            event,
            EventParamName(kEventParamDirectObject),
            EventParamType(typeEventHotKeyID),
            nil,
            MemoryLayout<EventHotKeyID>.size,
            nil,
            &hotKeyID
        )
        guard status == noErr else {
            return OSStatus(eventNotHandledErr)
        }

        let rawID = hotKeyID.id
        Task { @MainActor in
            guard !self.isRecordingSuspended,
                  let action = GlobalHotKeyAction(carbonID: rawID) else {
                return
            }
            _ = self.dispatchAction(action)
        }
        return noErr
    }

    @discardableResult
    private func dispatchAction(_ action: GlobalHotKeyAction) -> Bool {
        onBindingTriggered?(binding(for: action))
        switch action {
        case .showTimeline:
            showTimeline()
            return true
        case .togglePasteStack:
            togglePasteStack()
            return true
        case .pastePlain:
            return pastePlain()
        }
    }

    // MARK: - Local Key Monitor

    private func installLocalMonitor() {
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            if self.handleLocal(event) {
                return nil
            }
            return event
        }
    }

    @discardableResult
    private func handleLocal(_ event: NSEvent) -> Bool {
        if isRecordingSuspended {
            return false
        }
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        let candidate = HotKeyBinding(
            keyCode: event.keyCode,
            modifiers: HotKeyModifiers(eventModifierFlags: flags)
        )

        // Dynamic match against configured global shortcuts while Paste It is key.
        for action in GlobalHotKeyAction.allCases {
            let current = binding(for: action)
            if current == candidate {
                return dispatchAction(action)
            }
        }

        guard flags.contains(.command),
              !flags.contains(.shift),
              !flags.contains(.option),
              !flags.contains(.control) else {
            return false
        }

        // ⌘, opens the unified SettingsWindowController window while Paste It is key.
        if event.keyCode == UInt16(kVK_ANSI_Comma), let openSettings {
            openSettings()
            return true
        }

        // ⌘E opens the editor for the currently selected clip while the panel is key.
        if event.keyCode == UInt16(kVK_ANSI_E) {
            return editSelected()
        }

        return false
    }
}

private func fourCharCode(_ string: String) -> OSType {
    var result: OSType = 0
    for scalar in string.unicodeScalars.prefix(4) {
        result = (result << 8) + OSType(scalar.value)
    }
    return result
}
