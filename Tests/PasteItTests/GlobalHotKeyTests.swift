import Carbon.HIToolbox
import Foundation
import Testing
@testable import PasteItCore

@Suite("GlobalHotKey")
struct GlobalHotKeyTests {
    @Test func defaultsAndCarbonIDsAreUniqueAndValid() {
        let actions = GlobalHotKeyAction.allCases
        #expect(actions.count == 3)
        #expect(Set(actions.map(\.carbonID)).count == actions.count)
        #expect(Set(actions.map(\.storageKey)).count == actions.count)

        let defaults = Dictionary(uniqueKeysWithValues: actions.map { ($0, $0.defaultBinding) })
        #expect(defaults[.showTimeline]?.displayString() == "⇧⌘V")
        #expect(defaults[.togglePasteStack]?.displayString() == "⇧⌘C")
        #expect(defaults[.pastePlain]?.displayString() == "⌃⌘V")

        for action in actions {
            #expect(GlobalHotKeyAction(carbonID: action.carbonID) == action)
            #expect(HotKeyValidator.validate(action.defaultBinding, for: action, existing: defaults) == nil)
        }
    }

    @Test func jsonRoundTripAndCorruptFallbacks() {
        let fallback = GlobalHotKeyAction.showTimeline.defaultBinding
        let custom = HotKeyBinding(keyCode: UInt16(kVK_ANSI_K), modifiers: [.control, .option, .command])
        let encoded = custom.encodeToJSON()
        #expect(HotKeyBinding.decode(from: encoded, fallback: fallback) == custom)

        #expect(HotKeyBinding.decode(from: "", fallback: fallback) == fallback)
        #expect(HotKeyBinding.decode(from: "{not-json", fallback: fallback) == fallback)

        // Bare key persisted manually should fall back safely.
        let bare = HotKeyBinding(keyCode: UInt16(kVK_ANSI_V), modifiers: [])
        #expect(HotKeyBinding.decode(from: bare.encodeToJSON(), fallback: fallback) == fallback)

        // Reserved single-Command shortcut should fall back safely.
        let cmdQ = HotKeyBinding(keyCode: UInt16(kVK_ANSI_Q), modifiers: [.command])
        #expect(HotKeyBinding.decode(from: cmdQ.encodeToJSON(), fallback: fallback) == fallback)
    }

    @Test func validatorChecksModifiersReservedKeysAndConflicts() {
        let existing: [GlobalHotKeyAction: HotKeyBinding] = [
            .showTimeline: GlobalHotKeyAction.showTimeline.defaultBinding,
            .togglePasteStack: GlobalHotKeyAction.togglePasteStack.defaultBinding,
            .pastePlain: GlobalHotKeyAction.pastePlain.defaultBinding
        ]

        // Missing primary modifier
        #expect(
            HotKeyValidator.validate(
                HotKeyBinding(keyCode: UInt16(kVK_ANSI_K), modifiers: []),
                for: .showTimeline,
                existing: existing
            ) == .missingModifier
        )
        #expect(
            HotKeyValidator.validate(
                HotKeyBinding(keyCode: UInt16(kVK_ANSI_K), modifiers: [.shift]),
                for: .showTimeline,
                existing: existing
            ) == .missingModifier
        )

        // Function keys work standalone or with modifiers
        #expect(
            HotKeyValidator.validate(
                HotKeyBinding(keyCode: UInt16(kVK_F5), modifiers: []),
                for: .showTimeline,
                existing: existing
            ) == nil
        )
        #expect(
            HotKeyValidator.validate(
                HotKeyBinding(keyCode: UInt16(kVK_F6), modifiers: [.shift]),
                for: .showTimeline,
                existing: existing
            ) == nil
        )

        // Unsupported keys
        #expect(
            HotKeyValidator.validate(
                HotKeyBinding(keyCode: UInt16(kVK_Escape), modifiers: [.command]),
                for: .showTimeline,
                existing: existing
            ) == .unsupportedKey
        )
        #expect(
            HotKeyValidator.validate(
                HotKeyBinding(keyCode: UInt16(kVK_Command), modifiers: [.command]),
                for: .showTimeline,
                existing: existing
            ) == .unsupportedKey
        )

        // Reserved system/editing chords
        for reservedCode in [kVK_ANSI_Q, kVK_ANSI_W, kVK_ANSI_C, kVK_ANSI_V, kVK_Space, kVK_ANSI_Comma] {
            #expect(
                HotKeyValidator.validate(
                    HotKeyBinding(keyCode: UInt16(reservedCode), modifiers: [.command]),
                    for: .showTimeline,
                    existing: existing
                ) == .reservedSystemShortcut
            )
        }

        // Intra-app conflict vs self-reassignment
        #expect(
            HotKeyValidator.validate(
                GlobalHotKeyAction.togglePasteStack.defaultBinding,
                for: .showTimeline,
                existing: existing
            ) == .conflictsWithAction(.togglePasteStack)
        )
        #expect(
            HotKeyValidator.validate(
                GlobalHotKeyAction.showTimeline.defaultBinding,
                for: .showTimeline,
                existing: existing
            ) == nil
        )
    }

    @Test func displayOrderingAndMenuKeyEquivalent() {
        let binding = HotKeyBinding(
            keyCode: UInt16(kVK_ANSI_K),
            modifiers: [.command, .shift, .option, .control]
        )
        #expect(binding.displayTokens() == ["⌃", "⌥", "⇧", "⌘", "K"])
        #expect(binding.displayString() == "⌃⌥⇧⌘K")
        #expect(binding.menuKeyEquivalent() == "k")

        let space = HotKeyBinding(keyCode: UInt16(kVK_Space), modifiers: [.control, .option])
        #expect(space.displayTokens() == ["⌃", "⌥", "Space"])
        #expect(space.menuKeyEquivalent() == " ")
    }
}
