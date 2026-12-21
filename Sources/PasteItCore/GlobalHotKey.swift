import AppKit
import Carbon.HIToolbox
import Foundation

/// Global system-wide hotkey actions exposed for customization.
public enum GlobalHotKeyAction: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case showTimeline
    case togglePasteStack
    case pastePlain

    public var id: String { rawValue }

    public var carbonID: UInt32 {
        switch self {
        case .showTimeline: return 1
        case .togglePasteStack: return 2
        case .pastePlain: return 3
        }
    }

    public init?(carbonID: UInt32) {
        switch carbonID {
        case 1: self = .showTimeline
        case 2: self = .togglePasteStack
        case 3: self = .pastePlain
        default: return nil
        }
    }

    public var storageKey: String {
        switch self {
        case .showTimeline: return "hotkey.showTimeline"
        case .togglePasteStack: return "hotkey.togglePasteStack"
        case .pastePlain: return "hotkey.pastePlain"
        }
    }

    public var defaultBinding: HotKeyBinding {
        switch self {
        case .showTimeline:
            return HotKeyBinding(keyCode: UInt16(kVK_ANSI_V), modifiers: [.command, .shift])
        case .togglePasteStack:
            return HotKeyBinding(keyCode: UInt16(kVK_ANSI_C), modifiers: [.command, .shift])
        case .pastePlain:
            return HotKeyBinding(keyCode: UInt16(kVK_ANSI_V), modifiers: [.command, .control])
        }
    }
}

/// Device-independent modifier bitmask stored in user preferences and mapped to Carbon/AppKit.
public struct HotKeyModifiers: OptionSet, Codable, Hashable, Sendable {
    private static let allAllowedMask: UInt32 = (1 << 0) | (1 << 1) | (1 << 2) | (1 << 3)
    public let rawValue: UInt32

    public init(rawValue: UInt32) {
        self.rawValue = rawValue & Self.allAllowedMask
    }

    public static let control = HotKeyModifiers(rawValue: 1 << 0)
    public static let option = HotKeyModifiers(rawValue: 1 << 1)
    public static let shift = HotKeyModifiers(rawValue: 1 << 2)
    public static let command = HotKeyModifiers(rawValue: 1 << 3)
    public static let allAllowed: HotKeyModifiers = [.control, .option, .shift, .command]

    public var hasPrimaryModifier: Bool {
        !intersection([.command, .control, .option]).isEmpty
    }

    public var carbonModifiers: UInt32 {
        var result: UInt32 = 0
        if contains(.command) { result |= UInt32(cmdKey) }
        if contains(.shift) { result |= UInt32(shiftKey) }
        if contains(.option) { result |= UInt32(optionKey) }
        if contains(.control) { result |= UInt32(controlKey) }
        return result
    }

    public var eventModifierFlags: NSEvent.ModifierFlags {
        var flags: NSEvent.ModifierFlags = []
        if contains(.control) { flags.insert(.control) }
        if contains(.option) { flags.insert(.option) }
        if contains(.shift) { flags.insert(.shift) }
        if contains(.command) { flags.insert(.command) }
        return flags
    }

    public init(eventModifierFlags: NSEvent.ModifierFlags) {
        let masked = eventModifierFlags.intersection([.control, .option, .shift, .command])
        var result: HotKeyModifiers = []
        if masked.contains(.control) { result.insert(.control) }
        if masked.contains(.option) { result.insert(.option) }
        if masked.contains(.shift) { result.insert(.shift) }
        if masked.contains(.command) { result.insert(.command) }
        self = result
    }

    /// Symbols ordered per Apple HIG (`⌃⌥⇧⌘`).
    public var displaySymbols: [String] {
        var symbols: [String] = []
        if contains(.control) { symbols.append("⌃") }
        if contains(.option) { symbols.append("⌥") }
        if contains(.shift) { symbols.append("⇧") }
        if contains(.command) { symbols.append("⌘") }
        return symbols
    }

    public var interactiveModifierTokens: [InteractiveKeyToken] {
        var tokens: [InteractiveKeyToken] = []
        if contains(.control) { tokens.append(.control) }
        if contains(.option) { tokens.append(.option) }
        if contains(.shift) { tokens.append(.shift) }
        if contains(.command) { tokens.append(.command) }
        return tokens
    }
}

public enum HotKeyValidationError: Equatable, Sendable {
    case unsupportedKey
    case missingModifier
    case reservedSystemShortcut
    case conflictsWithAction(GlobalHotKeyAction)
}

/// Serializable global hotkey chord storing virtual key code + modifier mask.
public struct HotKeyBinding: Codable, Equatable, Hashable, Sendable {
    public let keyCode: UInt16
    public let modifiers: HotKeyModifiers

    public init(keyCode: UInt16, modifiers: HotKeyModifiers) {
        self.keyCode = keyCode
        self.modifiers = modifiers
    }

    public var isFunctionKey: Bool {
        Self.functionKeyLabels[Int(keyCode)] != nil
    }

    public func encodeToJSON() -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(self),
              let string = String(data: data, encoding: .utf8) else {
            return ""
        }
        return string
    }

    public static func decode(from json: String, fallback: HotKeyBinding) -> HotKeyBinding {
        guard !json.isEmpty,
              let data = json.data(using: .utf8),
              let decoded = try? JSONDecoder().decode(HotKeyBinding.self, from: data),
              HotKeyValidator.validateFormat(decoded) == nil else {
            return fallback
        }
        return decoded
    }

    /// Translates a virtual key code using the active macOS keyboard layout when available.
    /// Should be called on the main actor / thread.
    @MainActor
    public static func translateKeyCodeWithCurrentLayout(_ keyCode: UInt16) -> String? {
        guard let source = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue(),
              let layoutDataRef = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else {
            return nil
        }
        let layoutData = Unmanaged<CFData>.fromOpaque(layoutDataRef).takeUnretainedValue() as Data
        return layoutData.withUnsafeBytes { rawBuffer -> String? in
            guard let layoutPtr = rawBuffer.bindMemory(to: UCKeyboardLayout.self).baseAddress else {
                return nil
            }
            var deadKeyState: UInt32 = 0
            var chars = [UniChar](repeating: 0, count: 4)
            var length: Int = 0
            let status = UCKeyTranslate(
                layoutPtr,
                keyCode,
                UInt16(kUCKeyActionDisplay),
                0,
                UInt32(LMGetKbdType()),
                OptionBits(kUCKeyTranslateNoDeadKeysBit),
                &deadKeyState,
                chars.count,
                &length,
                &chars
            )
            guard status == noErr, length > 0 else { return nil }
            let translated = String(utf16CodeUnits: chars, count: length)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return translated.isEmpty ? nil : translated
        }
    }

    public func keyLabel(layoutTranslator: ((UInt16) -> String?)? = nil) -> String {
        let code = Int(keyCode)
        if let special = Self.specialKeyLabels[code] {
            return special
        }
        if let fn = Self.functionKeyLabels[code] {
            return fn
        }
        if let keypad = Self.keypadKeyLabels[code] {
            return keypad
        }
        if let translated = layoutTranslator?(keyCode), !translated.isEmpty {
            return translated.uppercased()
        }
        if let ansi = Self.ansiKeyLabels[code] {
            return ansi
        }
        return "Key \(keyCode)"
    }

    public func displayTokens(layoutTranslator: ((UInt16) -> String?)? = nil) -> [String] {
        modifiers.displaySymbols + [keyLabel(layoutTranslator: layoutTranslator)]
    }

    public func displayString(layoutTranslator: ((UInt16) -> String?)? = nil) -> String {
        displayTokens(layoutTranslator: layoutTranslator).joined()
    }

    /// Lowercase key equivalent suitable for `NSMenuItem` paired with `modifiers.eventModifierFlags`.
    public func menuKeyEquivalent(layoutTranslator: ((UInt16) -> String?)? = nil) -> String {
        let code = Int(keyCode)
        if let specialEquiv = Self.specialMenuEquivalents[code] {
            return specialEquiv
        }
        if let fnScalar = Self.functionMenuEquivalents[code], let scalar = UnicodeScalar(fnScalar) {
            return String(scalar)
        }
        if let keypad = Self.keypadMenuEquivalents[code] {
            return keypad
        }
        if let translated = layoutTranslator?(keyCode), !translated.isEmpty {
            return translated.lowercased()
        }
        if let ansi = Self.ansiKeyLabels[code] {
            return ansi.lowercased()
        }
        return ""
    }

    public var interactiveTokens: [InteractiveKeyToken]? {
        let keyToken: InteractiveKeyToken
        switch Int(keyCode) {
        case kVK_ANSI_C: keyToken = .c
        case kVK_ANSI_V: keyToken = .v
        case kVK_ANSI_T: keyToken = .t
        case kVK_ANSI_E: keyToken = .e
        case kVK_Space: keyToken = .space
        case kVK_Return, kVK_ANSI_KeypadEnter: keyToken = .returnKey
        default: return nil
        }
        return modifiers.interactiveModifierTokens + [keyToken]
    }

    // MARK: - Key Code Tables

    fileprivate static let specialKeyLabels: [Int: String] = [
        kVK_Space: "Space",
        kVK_Return: "↩",
        kVK_ANSI_KeypadEnter: "↩",
        kVK_Tab: "⇥",
        kVK_Delete: "⌫",
        kVK_ForwardDelete: "⌦",
        kVK_LeftArrow: "←",
        kVK_RightArrow: "→",
        kVK_UpArrow: "↑",
        kVK_DownArrow: "↓",
        kVK_Home: "↖",
        kVK_End: "↘",
        kVK_PageUp: "⇞",
        kVK_PageDown: "⇟"
    ]

    fileprivate static let specialMenuEquivalents: [Int: String] = [
        kVK_Space: " ",
        kVK_Return: "\r",
        kVK_ANSI_KeypadEnter: "\r",
        kVK_Tab: "\t",
        kVK_Delete: "\u{08}",
        kVK_ForwardDelete: String(UnicodeScalar(NSDeleteFunctionKey)!),
        kVK_LeftArrow: String(UnicodeScalar(NSLeftArrowFunctionKey)!),
        kVK_RightArrow: String(UnicodeScalar(NSRightArrowFunctionKey)!),
        kVK_UpArrow: String(UnicodeScalar(NSUpArrowFunctionKey)!),
        kVK_DownArrow: String(UnicodeScalar(NSDownArrowFunctionKey)!),
        kVK_Home: String(UnicodeScalar(NSHomeFunctionKey)!),
        kVK_End: String(UnicodeScalar(NSEndFunctionKey)!),
        kVK_PageUp: String(UnicodeScalar(NSPageUpFunctionKey)!),
        kVK_PageDown: String(UnicodeScalar(NSPageDownFunctionKey)!)
    ]

    fileprivate static let functionKeyLabels: [Int: String] = [
        kVK_F1: "F1", kVK_F2: "F2", kVK_F3: "F3", kVK_F4: "F4",
        kVK_F5: "F5", kVK_F6: "F6", kVK_F7: "F7", kVK_F8: "F8",
        kVK_F9: "F9", kVK_F10: "F10", kVK_F11: "F11", kVK_F12: "F12",
        kVK_F13: "F13", kVK_F14: "F14", kVK_F15: "F15", kVK_F16: "F16",
        kVK_F17: "F17", kVK_F18: "F18", kVK_F19: "F19", kVK_F20: "F20"
    ]

    fileprivate static let functionMenuEquivalents: [Int: Int] = [
        kVK_F1: NSF1FunctionKey, kVK_F2: NSF2FunctionKey, kVK_F3: NSF3FunctionKey, kVK_F4: NSF4FunctionKey,
        kVK_F5: NSF5FunctionKey, kVK_F6: NSF6FunctionKey, kVK_F7: NSF7FunctionKey, kVK_F8: NSF8FunctionKey,
        kVK_F9: NSF9FunctionKey, kVK_F10: NSF10FunctionKey, kVK_F11: NSF11FunctionKey, kVK_F12: NSF12FunctionKey,
        kVK_F13: NSF13FunctionKey, kVK_F14: NSF14FunctionKey, kVK_F15: NSF15FunctionKey, kVK_F16: NSF16FunctionKey,
        kVK_F17: NSF17FunctionKey, kVK_F18: NSF18FunctionKey, kVK_F19: NSF19FunctionKey, kVK_F20: NSF20FunctionKey
    ]

    fileprivate static let keypadKeyLabels: [Int: String] = [
        kVK_ANSI_Keypad0: "Num 0", kVK_ANSI_Keypad1: "Num 1", kVK_ANSI_Keypad2: "Num 2",
        kVK_ANSI_Keypad3: "Num 3", kVK_ANSI_Keypad4: "Num 4", kVK_ANSI_Keypad5: "Num 5",
        kVK_ANSI_Keypad6: "Num 6", kVK_ANSI_Keypad7: "Num 7", kVK_ANSI_Keypad8: "Num 8",
        kVK_ANSI_Keypad9: "Num 9", kVK_ANSI_KeypadDecimal: "Num .", kVK_ANSI_KeypadMultiply: "Num *",
        kVK_ANSI_KeypadPlus: "Num +", kVK_ANSI_KeypadDivide: "Num /", kVK_ANSI_KeypadMinus: "Num -",
        kVK_ANSI_KeypadEquals: "Num ="
    ]

    fileprivate static let keypadMenuEquivalents: [Int: String] = [
        kVK_ANSI_Keypad0: "0", kVK_ANSI_Keypad1: "1", kVK_ANSI_Keypad2: "2",
        kVK_ANSI_Keypad3: "3", kVK_ANSI_Keypad4: "4", kVK_ANSI_Keypad5: "5",
        kVK_ANSI_Keypad6: "6", kVK_ANSI_Keypad7: "7", kVK_ANSI_Keypad8: "8",
        kVK_ANSI_Keypad9: "9", kVK_ANSI_KeypadDecimal: ".", kVK_ANSI_KeypadMultiply: "*",
        kVK_ANSI_KeypadPlus: "+", kVK_ANSI_KeypadDivide: "/", kVK_ANSI_KeypadMinus: "-",
        kVK_ANSI_KeypadEquals: "="
    ]

    fileprivate static let ansiKeyLabels: [Int: String] = [
        kVK_ANSI_A: "A", kVK_ANSI_B: "B", kVK_ANSI_C: "C", kVK_ANSI_D: "D",
        kVK_ANSI_E: "E", kVK_ANSI_F: "F", kVK_ANSI_G: "G", kVK_ANSI_H: "H",
        kVK_ANSI_I: "I", kVK_ANSI_J: "J", kVK_ANSI_K: "K", kVK_ANSI_L: "L",
        kVK_ANSI_M: "M", kVK_ANSI_N: "N", kVK_ANSI_O: "O", kVK_ANSI_P: "P",
        kVK_ANSI_Q: "Q", kVK_ANSI_R: "R", kVK_ANSI_S: "S", kVK_ANSI_T: "T",
        kVK_ANSI_U: "U", kVK_ANSI_V: "V", kVK_ANSI_W: "W", kVK_ANSI_X: "X",
        kVK_ANSI_Y: "Y", kVK_ANSI_Z: "Z",
        kVK_ANSI_0: "0", kVK_ANSI_1: "1", kVK_ANSI_2: "2", kVK_ANSI_3: "3",
        kVK_ANSI_4: "4", kVK_ANSI_5: "5", kVK_ANSI_6: "6", kVK_ANSI_7: "7",
        kVK_ANSI_8: "8", kVK_ANSI_9: "9",
        kVK_ANSI_Minus: "-", kVK_ANSI_Equal: "=",
        kVK_ANSI_LeftBracket: "[", kVK_ANSI_RightBracket: "]",
        kVK_ANSI_Backslash: "\\", kVK_ANSI_Semicolon: ";",
        kVK_ANSI_Quote: "'", kVK_ANSI_Comma: ",",
        kVK_ANSI_Period: ".", kVK_ANSI_Slash: "/",
        kVK_ANSI_Grave: "`"
    ]
}

/// Validates global hotkey candidates against modifier, reserved-shortcut, and intra-app conflict rules.
public enum HotKeyValidator {
    private static let reservedSingleCommandKeys: Set<Int> = [
        kVK_ANSI_Q,
        kVK_ANSI_W,
        kVK_ANSI_H,
        kVK_ANSI_M,
        kVK_Tab,
        kVK_Space,
        kVK_ANSI_C,
        kVK_ANSI_V,
        kVK_ANSI_X,
        kVK_ANSI_Z,
        kVK_ANSI_A,
        kVK_ANSI_Comma
    ]

    public static func isSupportedKeyCode(_ keyCode: UInt16) -> Bool {
        let code = Int(keyCode)
        return HotKeyBinding.ansiKeyLabels[code] != nil
            || HotKeyBinding.keypadKeyLabels[code] != nil
            || HotKeyBinding.specialKeyLabels[code] != nil
            || HotKeyBinding.functionKeyLabels[code] != nil
    }

    public static func validateFormat(_ binding: HotKeyBinding) -> HotKeyValidationError? {
        guard isSupportedKeyCode(binding.keyCode) else {
            return .unsupportedKey
        }
        if !binding.isFunctionKey && !binding.modifiers.hasPrimaryModifier {
            return .missingModifier
        }
        if binding.modifiers == [.command], reservedSingleCommandKeys.contains(Int(binding.keyCode)) {
            return .reservedSystemShortcut
        }
        return nil
    }

    public static func validate(
        _ binding: HotKeyBinding,
        for action: GlobalHotKeyAction,
        existing: [GlobalHotKeyAction: HotKeyBinding]
    ) -> HotKeyValidationError? {
        if let error = validateFormat(binding) {
            return error
        }
        for other in GlobalHotKeyAction.allCases where other != action {
            if existing[other] == binding {
                return .conflictsWithAction(other)
            }
        }
        return nil
    }
}
