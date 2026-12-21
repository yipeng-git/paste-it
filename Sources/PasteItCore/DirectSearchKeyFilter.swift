import Foundation

/// Pure key-classification rules deciding whether a keyDown in the timeline
/// browsing state should focus the search field and forward the original `NSEvent`
/// directly into `NSTextInputContext` (preserving ASCII and CJK IME composition).
public enum DirectSearchKeyFilter {
    public struct ModifierFlags: OptionSet, Sendable {
        public let rawValue: Int

        public init(rawValue: Int) {
            self.rawValue = rawValue
        }

        public static let shift = ModifierFlags(rawValue: 1 << 0)
        public static let command = ModifierFlags(rawValue: 1 << 1)
        public static let control = ModifierFlags(rawValue: 1 << 2)
        public static let option = ModifierFlags(rawValue: 1 << 3)
    }

    private static let excludedKeyCodes: Set<Int> = [
        49,  // Space (quick preview)
        36,  // Return
        76,  // Keypad Enter
        53,  // Escape
        48,  // Tab
        51,  // Delete (Backspace)
        117, // Forward Delete
        114, // Help
        57,  // Caps Lock
        123, // Left Arrow
        124, // Right Arrow
        125, // Down Arrow
        126, // Up Arrow
        115, // Home
        119, // End
        116, // Page Up
        121, // Page Down
        // F1–F20
        122, 120, 99, 118, 96, 97, 98, 100, 101, 109,
        103, 111, 105, 107, 113, 106, 64, 79, 80, 90
    ]

    public static func shouldTrigger(
        keyCode: Int,
        charactersIgnoringModifiers: String?,
        modifiers: ModifierFlags
    ) -> Bool {
        if modifiers.contains(.command) || modifiers.contains(.control) || modifiers.contains(.option) {
            return false
        }
        if excludedKeyCodes.contains(keyCode) {
            return false
        }
        guard let characters = charactersIgnoringModifiers, !characters.isEmpty else {
            return false
        }
        let scalars = characters.unicodeScalars
        if scalars.contains(where: isControlOrFunctionScalar) {
            return false
        }
        return scalars.contains(where: isPrintableSearchStarter)
    }

    private static func isControlOrFunctionScalar(_ scalar: Unicode.Scalar) -> Bool {
        scalar.value < 0x20
            || scalar.value == 0x7F
            || (0xF700...0xF8FF).contains(scalar.value)
    }

    private static func isPrintableSearchStarter(_ scalar: Unicode.Scalar) -> Bool {
        !isControlOrFunctionScalar(scalar) && !CharacterSet.whitespacesAndNewlines.contains(scalar)
    }
}
