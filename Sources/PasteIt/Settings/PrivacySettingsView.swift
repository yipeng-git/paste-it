import AppKit
import SwiftUI
import UniformTypeIdentifiers
import PasteItCore

struct PrivacySettingsView: View {
    @ObservedObject var settings: AppSettings

    @State private var installedApps: [InstalledApp] = []
    @State private var isLoadingApps = false
    @State private var isShowingAddSheet = false
    @State private var didCopyMCPURL = false
    @State private var hasHandoffDaemonDesync = false

    var body: some View {
        Form {
            Section(L10n.tr("settings.group.permissions", default: "System Permissions")) {
                DirectPastePermissionView(showsReadyDetail: true)
                PasteboardAccessPermissionRow()
            }

            Section {
                Toggle(
                    L10n.tr(
                        "privacy.universalClipboardToggle",
                        default: "Capture Universal Clipboard from iPhone & iPad"
                    ),
                    isOn: $settings.captureUniversalClipboard
                )

                if hasHandoffDaemonDesync {
                    HStack(alignment: .center, spacing: 12) {
                        Image(systemName: "exclamationmark.arrow.triangle.2.circlepath")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.orange)
                            .frame(width: 30, height: 30)
                            .background(
                                Color.orange.opacity(0.14),
                                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                            )
                            .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(
                                L10n.tr(
                                    "privacy.handoffDesyncTitle",
                                    default: "macOS Handoff needs a refresh"
                                )
                            )
                            .font(.callout.weight(.medium))

                            Text(
                                L10n.tr(
                                    "privacy.handoffDesyncDetail",
                                    default: "macOS restarted its clipboard service in the background, which pauses Mac → iPhone sync. Toggle Handoff off and back on in System Settings (or restart your Mac) to recover."
                                )
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer(minLength: 8)

                        Button(L10n.tr("privacy.openHandoffSettings", default: "AirDrop & Handoff…")) {
                            Self.openHandoffSystemSettings()
                        }
                        .controlSize(.small)
                    }
                    .padding(.vertical, 2)
                } else {
                    HStack(spacing: 10) {
                        Image(systemName: "laptopcomputer.and.iphone")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.secondary)
                            .frame(width: 22)
                            .accessibilityHidden(true)

                        Text(
                            L10n.tr(
                                "privacy.universalClipboardHint",
                                default: "Requires same Apple Account, Wi-Fi, Bluetooth, and Handoff on both devices."
                            )
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                        Spacer(minLength: 8)

                        Button(L10n.tr("privacy.openHandoffSettings", default: "AirDrop & Handoff…")) {
                            Self.openHandoffSystemSettings()
                        }
                        .controlSize(.small)
                    }
                    .padding(.vertical, 2)
                }
            } header: {
                Text(L10n.tr("privacy.universalClipboardSection", default: "Universal Clipboard (Handoff)"))
            } footer: {
                Text(
                    L10n.tr(
                        "privacy.universalClipboardFooter",
                        default: "macOS delivers nearby iPhone and iPad copies via Continuity. When off, Paste It skips remote clipboard items without affecting native ⌘V in other apps."
                    )
                )
            }

            Section {
                if ignoredApps.isEmpty {
                    HStack(spacing: 10) {
                        Image(systemName: "app.dashed")
                            .font(.system(size: 16))
                            .foregroundStyle(.secondary)
                            .frame(width: 28, height: 28)

                        Text(L10n.tr("privacy.noIgnoredApps", default: "No ignored apps"))
                            .foregroundStyle(.secondary)

                        Spacer()
                    }
                    .padding(.vertical, 4)
                } else {
                    ForEach(ignoredApps) { app in
                        HStack(spacing: 10) {
                            Image(nsImage: app.icon)
                                .resizable()
                                .frame(width: 28, height: 28)

                            if app.name == app.bundleIdentifier {
                                Text(app.bundleIdentifier)
                                    .font(.callout.monospaced())
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            } else {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(app.name)
                                        .lineLimit(1)
                                    Text(app.bundleIdentifier)
                                        .font(.caption2.monospaced())
                                        .foregroundStyle(.tertiary)
                                        .lineLimit(1)
                                }
                            }

                            Spacer()

                            Button(role: .destructive) {
                                removeApp(bundleID: app.bundleIdentifier)
                            } label: {
                                Image(systemName: "minus.circle")
                                    .font(.system(size: 13))
                                    .foregroundStyle(.secondary)
                                    .frame(width: 24, height: 24)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.borderless)
                            .help(L10n.tr("privacy.removeApp", default: "Remove App"))
                        }
                        .padding(.vertical, 1)
                        .contextMenu {
                            Button(L10n.tr("privacy.removeApp", default: "Remove App"), role: .destructive) {
                                removeApp(bundleID: app.bundleIdentifier)
                            }
                        }
                    }
                }

                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(.green)
                        Text(L10n.tr("privacy.protectedInlineBadge", default: "Password & transient pasteboard markers are skipped automatically"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 8)

                    Button {
                        isShowingAddSheet = true
                        loadAppsIfNeeded()
                    } label: {
                        Label(L10n.tr("privacy.addApp", default: "Add App"), systemImage: "plus")
                    }
                    .controlSize(.small)
                }
                .padding(.top, 2)
            } header: {
                Text(L10n.tr("privacy.ignoredApps", default: "Ignored Apps"))
            } footer: {
                Text(L10n.tr("privacy.ignoredAppsFooter", default: "Copies made in these apps are never saved to history. Use this for password managers and other sensitive apps."))
            }

            // Local MCP Server (Agent Integration)
            Section {
                Toggle(
                    L10n.tr("privacy.mcpEnable", default: "Enable local MCP server"),
                    isOn: Binding(
                        get: { settings.agentAPIEnabled },
                        set: { enabled in
                            AppRuntime.shared.setAgentAPIEnabled(enabled, copyURLOnEnable: false)
                        }
                    )
                )

                HStack(spacing: 10) {
                    Circle()
                        .fill(settings.agentAPIEnabled ? Color.green : Color.secondary.opacity(0.35))
                        .frame(width: 8, height: 8)

                    Text(AgentAPIServer.defaultBaseURL)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(settings.agentAPIEnabled ? .primary : .secondary)
                        .textSelection(.enabled)

                    Text(L10n.tr("privacy.mcpReadOnlyBadge", default: "Loopback · Read-only"))
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Color.primary.opacity(0.06), in: Capsule())

                    Spacer()

                    Button {
                        AppRuntime.shared.copyAgentAPIURLAction()
                        didCopyMCPURL = true
                        Task { @MainActor in
                            try? await Task.sleep(for: .seconds(1.5))
                            didCopyMCPURL = false
                        }
                    } label: {
                        if didCopyMCPURL {
                            Label(L10n.tr("privacy.mcpCopied", default: "Copied"), systemImage: "checkmark")
                        } else {
                            Label(L10n.tr("menu.copyMcpURL", default: "Copy MCP URL"), systemImage: "doc.on.doc")
                        }
                    }
                    .controlSize(.small)
                }
                .padding(.vertical, 2)
            } header: {
                Text(L10n.tr("privacy.mcpSection", default: "Local MCP Server"))
            } footer: {
                Text(L10n.tr("privacy.mcpFooter", default: "Lets local AI agents search and read your clipboard history over 127.0.0.1 while Paste It is running. Timeline, capture, and settings modification are never exposed."))
            }

            Section {
                Toggle(
                    L10n.tr("privacy.shareAnalytics", default: "Share anonymous usage analytics"),
                    isOn: Binding(
                        get: { settings.analyticsEnabled },
                        set: { enabled in
                            settings.analyticsEnabled = enabled
                            Analytics.setEnabled(enabled)
                        }
                    )
                )

                DisclosureGroup(L10n.tr("privacy.whatWeCollect", default: "What we collect")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(L10n.tr("privacy.eventsBlurb", default: "Events help improve Paste It (activation, panel use, updates). Data is anonymous and sent to PostHog when enabled."))
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(L10n.tr("privacy.neverCollected", default: "Never collected"))
                            .font(.caption.weight(.semibold))
                        ForEach(AnalyticsCatalog.neverCollected, id: \.self) { item in
                            Text("· \(item)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Text(L10n.tr("privacy.productEvents", default: "Product events"))
                            .font(.caption.weight(.semibold))
                            .padding(.top, 4)
                        ForEach(AnalyticsCatalog.lifecycleEvents + AnalyticsCatalog.productEvents) { event in
                            VStack(alignment: .leading, spacing: 1) {
                                Text(event.name)
                                    .font(.caption.monospaced())
                                Text(event.summary)
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                        }

                        if let url = AnalyticsCatalog.documentationURL {
                            Link(L10n.tr("privacy.fullDisclosure", default: "Full disclosure on GitHub"), destination: url)
                                .font(.caption)
                                .padding(.top, 4)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 4)
                }
            } header: {
                Text(L10n.tr("privacy.analytics", default: "Analytics"))
            } footer: {
                Text(
                    L10n.tr(
                        "privacy.analyticsFooter",
                        default: "Optional. Off means no events are sent. See %@ in the open-source repo.",
                        AnalyticsCatalog.documentationPath
                    )
                )
            }
        }
        .formStyle(.grouped)
        .sheet(isPresented: $isShowingAddSheet) {
            AddIgnoredAppSheet(
                installedApps: installedApps,
                isLoading: isLoadingApps,
                alreadyIgnored: settings.ignoredBundleIdentifiers,
                onAdd: { app in
                    var next = settings.ignoredBundleIdentifiers
                    next.insert(app.bundleIdentifier)
                    settings.ignoredBundleIdentifiers = next
                    isShowingAddSheet = false
                },
                onCancel: { isShowingAddSheet = false },
                onChooseFromDisk: { presentOpenPanel() }
            )
            .frame(width: 420, height: 480)
        }
        .onAppear {
            loadAppsIfNeeded()
            refreshHandoffDaemonDesync()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            refreshHandoffDaemonDesync()
        }
    }

    private func refreshHandoffDaemonDesync() {
        Task.detached(priority: .utility) {
            let desynced = UniversalClipboardSupport.detectCurrentUserOutboundDaemonDesync()
            await MainActor.run {
                hasHandoffDaemonDesync = desynced
            }
        }
    }

    private var ignoredApps: [InstalledApp] {
        let byID = Dictionary(uniqueKeysWithValues: installedApps.map { ($0.bundleIdentifier, $0) })
        return settings.ignoredBundleIdentifiers.sorted().map { bundleID in
            if let app = byID[bundleID] {
                return app
            }
            return InstalledApp.placeholder(bundleIdentifier: bundleID)
        }
    }

    private func removeApp(bundleID: String) {
        var next = settings.ignoredBundleIdentifiers
        next.remove(bundleID)
        settings.ignoredBundleIdentifiers = next
    }

    private func loadAppsIfNeeded() {
        guard installedApps.isEmpty else { return }
        isLoadingApps = true
        Task.detached(priority: .userInitiated) {
            let apps = InstalledAppCatalog.load()
            await MainActor.run {
                installedApps = apps
                isLoadingApps = false
            }
        }
    }

    private func presentOpenPanel() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.message = L10n.tr("privacy.chooseAppPanel", default: "Choose an app to ignore")
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard let bundle = Bundle(url: url),
              let bundleID = bundle.bundleIdentifier,
              !bundleID.isEmpty
        else { return }

        var next = settings.ignoredBundleIdentifiers
        next.insert(bundleID)
        settings.ignoredBundleIdentifiers = next
        isShowingAddSheet = false

        let name = (bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String)
            ?? (bundle.object(forInfoDictionaryKey: "CFBundleName") as? String)
            ?? url.deletingPathExtension().lastPathComponent
        let icon = NSWorkspace.shared.icon(forFile: url.path)
        icon.size = NSSize(width: 32, height: 32)
        if !installedApps.contains(where: { $0.bundleIdentifier == bundleID }) {
            installedApps.append(
                InstalledApp(
                    bundleIdentifier: bundleID,
                    name: name,
                    icon: icon,
                    path: url.path
                )
            )
            installedApps.sort {
                $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
        }
    }

    static func openHandoffSystemSettings() {
        let candidates = [
            "x-apple.systempreferences:com.apple.AirDrop-Handoff-Settings.extension",
            "x-apple.systempreferences:com.apple.preference.general"
        ]
        for raw in candidates {
            if let url = URL(string: raw), NSWorkspace.shared.open(url) {
                return
            }
        }
        NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/System Settings.app"))
    }

    static func openPasteboardPrivacySystemSettings() {
        let candidates = [
            "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Pasteboard",
            "x-apple.systempreferences:com.apple.preference.security?Privacy_Pasteboard",
            "x-apple.systempreferences:com.apple.preference.security"
        ]
        for raw in candidates {
            if let url = URL(string: raw), NSWorkspace.shared.open(url) {
                return
            }
        }
        NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/System Settings.app"))
    }
}

private struct PasteboardAccessPermissionRow: View {
    private enum Status {
        case ready
        case ask
        case denied
    }

    @State private var status: Status = Self.currentStatus()

    var body: some View {
        if #available(macOS 15.4, *) {
            rowContent
                .onAppear { status = Self.currentStatus() }
                .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
                    status = Self.currentStatus()
                }
        }
    }

    private var tintColor: Color {
        switch status {
        case .ready: return .green
        case .ask: return .orange
        case .denied: return .red
        }
    }

    private var symbolName: String {
        switch status {
        case .ready: return "doc.on.clipboard.fill"
        case .ask: return "questionmark.circle.fill"
        case .denied: return "exclamationmark.triangle.fill"
        }
    }

    private var titleText: String {
        switch status {
        case .ready:
            return L10n.tr("privacy.pasteboardAccessReady", default: "Clipboard reading is allowed")
        case .ask:
            return L10n.tr("privacy.pasteboardAccessAsk", default: "Clipboard reading asks for confirmation")
        case .denied:
            return L10n.tr("privacy.pasteboardAccessDenied", default: "Clipboard reading is blocked by macOS")
        }
    }

    private var detailText: String {
        switch status {
        case .ready:
            return L10n.tr(
                "privacy.pasteboardAccessReadyDetail",
                default: "Paste It can capture local copies and incoming Universal Clipboard items in the background."
            )
        case .ask:
            return L10n.tr(
                "privacy.pasteboardAccessAskDetail",
                default: "Choose Always Allow for Paste It in Privacy & Security → Paste from Other Apps to avoid repeated prompts."
            )
        case .denied:
            return L10n.tr(
                "privacy.pasteboardAccessDeniedDetail",
                default: "Allow Paste It in Privacy & Security → Paste from Other Apps so local and iPhone Handoff copies can be captured."
            )
        }
    }

    private var rowContent: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: symbolName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(tintColor)
                .frame(width: 30, height: 30)
                .background(
                    tintColor.opacity(0.14),
                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                )
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(titleText)
                    .font(.callout.weight(.medium))

                Text(detailText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            if status == .ready {
                Text(L10n.tr("settings.statusReady", default: "Ready"))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.green)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.green.opacity(0.14), in: Capsule())
            } else {
                Button(L10n.tr("privacy.openPasteboardPrivacy", default: "Allow Access…")) {
                    PrivacySettingsView.openPasteboardPrivacySystemSettings()
                }
                .controlSize(.small)
            }
        }
        .padding(.vertical, 2)
    }

    private static func currentStatus() -> Status {
        if #available(macOS 15.4, *) {
            switch NSPasteboard.general.accessBehavior {
            case .default, .alwaysAllow:
                return .ready
            case .ask:
                return .ask
            case .alwaysDeny:
                return .denied
            @unknown default:
                return .ready
            }
        }
        return .ready
    }
}

private struct AddIgnoredAppSheet: View {
    let installedApps: [InstalledApp]
    let isLoading: Bool
    let alreadyIgnored: Set<String>
    let onAdd: (InstalledApp) -> Void
    let onCancel: () -> Void
    let onChooseFromDisk: () -> Void

    @State private var searchText = ""

    private var candidates: [InstalledApp] {
        let available = installedApps.filter { !alreadyIgnored.contains($0.bundleIdentifier) }
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return available }
        return available.filter {
            $0.name.localizedCaseInsensitiveContains(query)
                || $0.bundleIdentifier.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(L10n.tr("privacy.addIgnoredApp", default: "Add Ignored App"))
                    .font(.headline)
                Spacer()
                Button(L10n.tr("privacy.chooseApp", default: "Choose…")) { onChooseFromDisk() }
            }
            .padding()

            TextField(L10n.tr("privacy.search", default: "Search"), text: $searchText)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)

            if isLoading && installedApps.isEmpty {
                ProgressView(L10n.tr("privacy.loadingApps", default: "Loading apps…"))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(candidates) { app in
                    Button {
                        onAdd(app)
                    } label: {
                        HStack(spacing: 10) {
                            Image(nsImage: app.icon)
                                .resizable()
                                .frame(width: 28, height: 28)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(app.name)
                                    .foregroundStyle(.primary)
                                Text(app.bundleIdentifier)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack {
                Spacer()
                Button(L10n.tr("common.cancel", default: "Cancel"), action: onCancel)
                    .keyboardShortcut(.cancelAction)
            }
            .padding()
        }
    }
}
