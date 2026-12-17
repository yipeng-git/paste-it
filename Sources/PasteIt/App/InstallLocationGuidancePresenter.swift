import AppKit
import PasteItCore

@MainActor
enum InstallLocationGuidancePresenter {
    enum Reason {
        case startup
        case manualUpdateCheck
    }

    enum UserAction {
        case terminatingForMove
        case continueInPlace
    }

    private static var isPresenting = false

    @discardableResult
    static func presentMoveToApplicationsAlert(reason: Reason) -> UserAction {
        guard !isPresenting else { return .continueInPlace }
        isPresenting = true
        defer { isPresenting = false }

        NSApp.activate(ignoringOtherApps: true)

        let alert = NSAlert()
        alert.alertStyle = .informational
        alert.icon = NSApp.applicationIconImage

        switch reason {
        case .startup:
            alert.messageText = L10n.tr(
                "installLocation.alert.title",
                default: "Move Paste It to Applications?"
            )
            alert.informativeText = L10n.tr(
                "installLocation.alert.message",
                default: "Paste It is running from a disk image or temporary folder. Move it to your Applications folder now so automatic updates and Launch at Login work reliably."
            )
        case .manualUpdateCheck:
            alert.messageText = L10n.tr(
                "installLocation.updateBlocked.title",
                default: "Move Paste It to Applications to Update"
            )
            alert.informativeText = L10n.tr(
                "installLocation.updateBlocked.message",
                default: "Updates can’t be installed while Paste It is running from a disk image or temporary folder. Move Paste It to Applications now to reopen it and enable updates."
            )
        }

        alert.addButton(
            withTitle: L10n.tr(
                "installLocation.alert.moveToApplications",
                default: "Move to Applications"
            )
        )
        alert.addButton(
            withTitle: L10n.tr(
                "installLocation.alert.continueAnyway",
                default: "Continue Anyway"
            )
        )

        let response = alert.runModal()
        guard response == .alertFirstButtonReturn else {
            return .continueInPlace
        }

        moveToApplicationsAndRelaunch()
        return .terminatingForMove
    }

    private static func moveToApplicationsAndRelaunch() {
        let sourceURL = Bundle.main.bundleURL.standardizedFileURL
        let applicationsURL = URL(fileURLWithPath: "/Applications", isDirectory: true)

        do {
            let installedURL = try BundleInstallLocation.relocateAppBundle(
                from: sourceURL,
                toApplicationsDirectory: applicationsURL
            )
            try scheduleRelaunchAfterExit(installedAppURL: installedURL)
        } catch {
            NSLog("Move to Applications fallback to Finder: \(error.localizedDescription)")
            NSWorkspace.shared.open(applicationsURL)
            NSWorkspace.shared.activateFileViewerSelecting([sourceURL])
        }

        NSApp.terminate(nil)
    }

    /// Waits for the current PID to release its SwiftData store, MCP port, and mounted
    /// DMG file handles before launching the newly installed `/Applications` bundle.
    private static func scheduleRelaunchAfterExit(installedAppURL: URL) throws {
        let pid = ProcessInfo.processInfo.processIdentifier
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = [
            "-c",
            "while kill -0 \(pid) 2>/dev/null; do sleep 0.1; done; /usr/bin/open \"$1\"",
            "pasteit-relaunch",
            installedAppURL.path
        ]
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try process.run()
    }
}
