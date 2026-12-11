import PasteItCore
import SwiftUI

@main
@MainActor
struct PasteItApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    private let runtime = AppRuntime.shared

    var body: some Scene {
        Settings {
            SettingsView(appState: runtime.state)
        }
        .commands {
            CommandGroup(replacing: .appSettings) {
                Button(L10n.tr("menu.preferences", default: "Preferences…")) {
                    SettingsWindowController.shared.show(appState: runtime.state)
                }
                .keyboardShortcut(",", modifiers: .command)
            }
        }
    }
}
