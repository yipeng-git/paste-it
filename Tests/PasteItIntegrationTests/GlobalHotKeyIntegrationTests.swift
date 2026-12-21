import AppKit
import Carbon.HIToolbox
import Foundation
import SwiftUI
import Testing
import PasteItCore
@testable import PasteIt

@MainActor
@Suite("GlobalHotKey integration", .serialized)
struct GlobalHotKeyIntegrationTests {
    @MainActor
    private final class Fixture {
        let suite = "PasteIt-HotKey-Tests-\(UUID())"
        let defaults: UserDefaults
        let settings: AppSettings

        init() {
            defaults = UserDefaults(suiteName: suite)!
            settings = AppSettings(defaults: defaults)
        }

        func close() {
            defaults.removePersistentDomain(forName: suite)
        }
    }

    @Test func settingsPersistenceSurvivesReinitializationAndResetsCleanly() {
        let f = Fixture()
        defer { f.close() }

        #expect(!f.settings.hasCustomHotKeys)
        let custom = HotKeyBinding(keyCode: UInt16(kVK_ANSI_K), modifiers: [.command, .option])
        f.settings.setHotKeyBinding(custom, for: .showTimeline)
        #expect(f.settings.hasCustomHotKeys)
        #expect(!f.settings.isDefaultHotKey(for: .showTimeline))

        let reopened = AppSettings(defaults: f.defaults)
        #expect(reopened.hotKeyBinding(for: .showTimeline) == custom)
        #expect(reopened.hotKeyBinding(for: .togglePasteStack) == GlobalHotKeyAction.togglePasteStack.defaultBinding)

        reopened.resetAllHotKeyBindings()
        #expect(!reopened.hasCustomHotKeys)
        #expect(reopened.hotKeyBinding(for: .showTimeline) == GlobalHotKeyAction.showTimeline.defaultBinding)
    }

    @Test func updatePersistsOnSuccessAndRollsBackAtomicallyOnFailure() {
        let f = Fixture()
        defer { f.close() }

        var registeredLog: [(GlobalHotKeyAction, HotKeyBinding)] = []
        let manager = HotkeyManager(
            settings: f.settings,
            showTimeline: {},
            togglePasteStack: {},
            pastePlain: { false },
            editSelected: { false },
            customRegistrar: { action, binding in
                registeredLog.append((action, binding))
                return true
            }
        )
        manager.start()
        defer { manager.stop() }
        #expect(manager.didRegisterShowTimelineHotKey)

        let custom = HotKeyBinding(keyCode: UInt16(kVK_ANSI_B), modifiers: [.control, .option])
        let okResult = manager.updateBinding(custom, for: .showTimeline)
        #expect(okResult == .updated(custom))
        #expect(manager.binding(for: .showTimeline) == custom)
        #expect(f.settings.hotKeyBinding(for: .showTimeline) == custom)

        // Validation failure leaves active binding and settings intact.
        let invalid = HotKeyBinding(keyCode: UInt16(kVK_ANSI_V), modifiers: [.command])
        #expect(manager.updateBinding(invalid, for: .showTimeline) == .validationFailed(.reservedSystemShortcut))
        #expect(manager.binding(for: .showTimeline) == custom)
        #expect(f.settings.hotKeyBinding(for: .showTimeline) == custom)

        // Simulate OS hotkey registration failure on the next candidate.
        let rejectedByOS = HotKeyBinding(keyCode: UInt16(kVK_ANSI_J), modifiers: [.control, .option])
        var failTarget = true
        let rollbackManager = HotkeyManager(
            settings: f.settings,
            showTimeline: {},
            togglePasteStack: {},
            pastePlain: { false },
            editSelected: { false },
            customRegistrar: { action, binding in
                if failTarget && binding == rejectedByOS { return false }
                registeredLog.append((action, binding))
                return true
            }
        )
        rollbackManager.start()
        defer { rollbackManager.stop() }
        registeredLog.removeAll()

        let failResult = rollbackManager.updateBinding(rejectedByOS, for: .showTimeline)
        #expect(failResult == .registrationFailed(restored: custom))
        #expect(rollbackManager.binding(for: .showTimeline) == custom)
        #expect(f.settings.hotKeyBinding(for: .showTimeline) == custom)
        #expect(registeredLog.contains { $0.0 == .showTimeline && $0.1 == custom })
        failTarget = false
    }

    @Test func resetAllHandlesSwappedDefaultsAndRecordingSuspension() {
        let f = Fixture()
        defer { f.close() }

        let swappedShow = GlobalHotKeyAction.togglePasteStack.defaultBinding
        let swappedStack = GlobalHotKeyAction.showTimeline.defaultBinding
        f.settings.setHotKeyBinding(swappedShow, for: .showTimeline)
        f.settings.setHotKeyBinding(swappedStack, for: .togglePasteStack)

        var registerCount = 0
        let manager = HotkeyManager(
            settings: f.settings,
            showTimeline: {},
            togglePasteStack: {},
            pastePlain: { false },
            editSelected: { false },
            customRegistrar: { _, _ in
                registerCount += 1
                return true
            }
        )
        manager.start()
        defer { manager.stop() }
        #expect(manager.didRegisterShowTimelineHotKey)

        // Suspend during recording -> unregisters active bindings; resume restores all 3.
        registerCount = 0
        manager.setRecordingSuspended(true)
        #expect(!manager.didRegisterShowTimelineHotKey)
        #expect(SettingsKeycapMonitor.shared.isRecordingSuspended)

        manager.setRecordingSuspended(false)
        #expect(manager.didRegisterShowTimelineHotKey)
        #expect(!SettingsKeycapMonitor.shared.isRecordingSuspended)
        #expect(registerCount == GlobalHotKeyAction.allCases.count)

        let results = manager.resetAllBindings()
        for action in GlobalHotKeyAction.allCases {
            #expect(results[action] == .updated(action.defaultBinding))
            #expect(manager.binding(for: action) == action.defaultBinding)
            #expect(f.settings.isDefaultHotKey(for: action))
        }
    }

    @Test func shortcutsSettingsTabRendersCleanlyInLightAndDarkAppearances() throws {
        let f = Fixture()
        defer { f.close() }
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("PasteItEphemeral-HotKeyUI-\(UUID())")
        let store = HistoryStore(ephemeralBlobRoot: root, settings: f.settings)
        defer { store.destroyEphemeralFiles() }
        let state = AppState(settings: f.settings, historyStore: store, searchService: SearchService())

        for appearanceName in [NSAppearance.Name.aqua, NSAppearance.Name.darkAqua] {
            let appearance = try #require(NSAppearance(named: appearanceName))
            let host = NSHostingView(
                rootView: SettingsView(appState: state, initialPage: .shortcuts)
                    .frame(width: 760, height: 540)
            )
            host.appearance = appearance
            host.frame = NSRect(x: 0, y: 0, width: 760, height: 540)
            host.layoutSubtreeIfNeeded()
            let rep = try #require(host.bitmapImageRepForCachingDisplay(in: host.bounds))
            host.cacheDisplay(in: host.bounds, to: rep)
            #expect(rep.pixelsWide >= 760)
            #expect(rep.pixelsHigh >= 540)
        }
    }

    @Test func keycapMonitorPulsesArbitraryCustomBindingAndClearsWhenSuspended() {
        let monitor = SettingsKeycapMonitor.shared
        let custom = HotKeyBinding(keyCode: UInt16(kVK_ANSI_K), modifiers: [.option, .command])
        let parts = custom.liveKeyParts
        let keyPart = parts.last!

        monitor.retainMonitoring()
        defer {
            monitor.isRecordingSuspended = false
            monitor.releaseMonitoring()
        }

        monitor.isRecordingSuspended = false
        #expect(monitor.visualState(for: keyPart, binding: custom, isMousePressed: false) == .idle)

        monitor.pulseTriggeredBinding(custom)
        #expect(monitor.visualState(for: keyPart, binding: custom, isMousePressed: false) == .completed)

        monitor.isRecordingSuspended = true
        #expect(monitor.visualState(for: keyPart, binding: custom, isMousePressed: false) == .idle)
    }
}
