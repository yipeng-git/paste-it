import AppKit
import Carbon.HIToolbox
import SwiftUI
import PasteItCore

struct SettingsView: View {
    // Accommodates Liquid Glass capsule insets on macOS 26 without wrapping or truncating sidebar labels.
    static let sidebarWidth: CGFloat = 236

    enum Page: Hashable {
        case general, shortcuts, history, organization, privacy, about

        var title: String {
            switch self {
            case .general:
                L10n.tr("settings.tab.general", default: "General")
            case .shortcuts:
                L10n.tr("settings.tab.shortcuts", default: "Shortcuts")
            case .history:
                L10n.tr("settings.tab.historyStorage", default: "History & Storage")
            case .organization:
                L10n.tr("settings.tab.stackFolders", default: "Stack & Folders")
            case .privacy:
                L10n.tr("settings.tab.privacyIntegrations", default: "Privacy & Integrations")
            case .about:
                L10n.tr("settings.tab.about", default: "About")
            }
        }

        var sidebarTitle: String {
            switch self {
            case .general:
                L10n.tr("settings.tab.general", default: "General")
            case .shortcuts:
                L10n.tr("settings.tab.shortcuts", default: "Shortcuts")
            case .history:
                L10n.tr("settings.sidebar.historyStorage", default: "History & Storage")
            case .organization:
                L10n.tr("settings.sidebar.stackFolders", default: "Stack & Folders")
            case .privacy:
                L10n.tr("settings.sidebar.privacyIntegrations", default: "Privacy & Integrations")
            case .about:
                L10n.tr("settings.tab.about", default: "About")
            }
        }

        var symbol: String {
            switch self {
            case .general: "gearshape.fill"
            case .shortcuts: "command"
            case .history: "clipboard.fill"
            case .organization: "square.3.layers.3d"
            case .privacy: "hand.raised.fill"
            case .about: "sparkles"
            }
        }

        var tint: Color {
            switch self {
            case .general: .gray
            case .shortcuts: .purple
            case .history: .teal
            case .organization: .indigo
            case .privacy: .blue
            case .about: .orange
            }
        }
    }

    @ObservedObject var appState: AppState
    @ObservedObject private var settings: AppSettings
    @ObservedObject private var historyStore: HistoryStore
    @ObservedObject private var updateChecker = UpdateChecker.shared
    /// Mirrors SMAppService registration; refreshed on appear and app activation
    /// so turning the login item off in System Settings is reflected here.
    @State private var launchAtLoginEnabled = LaunchAtLoginManager.isEnabled
    @State private var pendingCleanup: PendingCleanup?
    @State private var selectedPage: Page? = .general
    @State private var accessibilityTrusted = SystemPasteSynthesizer.isAccessibilityTrusted
    @State private var storageSummary = StorageUsageSummary()
    @State private var recordingAction: GlobalHotKeyAction?
    @State private var shortcutErrors: [GlobalHotKeyAction: String] = [:]

    private struct PendingCleanup: Identifiable {
        let id = UUID()
        let ids: Set<UUID>
        let keepSaved: Bool
        let retention: AppSettings.KeepHistory?
        var maxItems: Int? = nil
    }

    init(appState: AppState, initialPage: Page = .general) {
        self.appState = appState
        _settings = ObservedObject(wrappedValue: appState.settings)
        _historyStore = ObservedObject(wrappedValue: appState.historyStore)
        _selectedPage = State(initialValue: initialPage)
    }

    var body: some View {
        // Standard navigation owns the Liquid Glass sidebar and toolbar on macOS 26.
        // Keep Form content on its system surface instead of layering glass over text.
        NavigationSplitView(columnVisibility: .constant(.all)) {
            List(selection: $selectedPage) {
                Section {
                    navigationRow(.general)
                    navigationRow(.shortcuts)
                    navigationRow(.history)
                    navigationRow(.organization)
                }
                Section {
                    navigationRow(.privacy)
                }
                Section {
                    navigationRow(.about)
                }
            }
            .listStyle(.sidebar)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                SidebarStatusFooterView(
                    isCapturePaused: settings.capturePaused,
                    clipCount: historyStore.clips.count,
                    isMCPEnabled: settings.agentAPIEnabled,
                    onToggleCapture: { settings.capturePaused.toggle() }
                )
            }
            .navigationSplitViewColumnWidth(
                min: Self.sidebarWidth,
                ideal: Self.sidebarWidth,
                max: Self.sidebarWidth
            )
            .toolbar(removing: .sidebarToggle)
        } detail: {
            detail
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .navigationTitle((selectedPage ?? .general).title)
        }
        .navigationSplitViewStyle(.balanced)
        .toggleStyle(.switch)
        .frame(minWidth: 760, minHeight: 540)
        .onAppear {
            SettingsKeycapMonitor.shared.watchedBindings = Array(settings.allHotKeyBindings.values)
            SettingsKeycapMonitor.shared.retainMonitoring()
            accessibilityTrusted = SystemPasteSynthesizer.isAccessibilityTrusted
            refreshStorageSummary()
        }
        .onChange(of: settings.allHotKeyBindings) { _, updated in
            SettingsKeycapMonitor.shared.watchedBindings = Array(updated.values)
        }
        .onDisappear {
            cancelShortcutRecording()
            SettingsKeycapMonitor.shared.releaseMonitoring()
        }
        .onChange(of: selectedPage) { _, page in
            cancelShortcutRecording()
            if page == .history {
                refreshStorageSummary()
            }
        }
        .onChange(of: historyStore.revision) { _, _ in
            if selectedPage == .history {
                refreshStorageSummary()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            accessibilityTrusted = SystemPasteSynthesizer.isAccessibilityTrusted
            if selectedPage == .history {
                refreshStorageSummary()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification)) { _ in
            cancelShortcutRecording()
        }
        .sheet(item: $pendingCleanup) { cleanup in
            VStack(alignment: .leading, spacing: 16) {
                Text(L10n.tr("removal.confirmTitle", default: "Review History Cleanup"))
                    .font(.headline)
                Text(L10n.tr("removal.confirmCount", default: "%lld clips will be permanently deleted. This cannot be undone and ends removal undo.", cleanup.ids.count))
                    .fixedSize(horizontal: false, vertical: true)
                Text(cleanup.keepSaved
                    ? L10n.tr("removal.keepSaved", default: "Pinned clips and clips in folders will be kept.")
                    : L10n.tr("removal.includeSaved", default: "This includes Pinned and every folder. The folders themselves will remain."))
                    .foregroundStyle(.secondary)
                if let retention = cleanup.retention {
                    Text(L10n.tr("removal.newRetention", default: "New retention period: %@", retention.title))
                }
                if let maxItems = cleanup.maxItems {
                    Text(
                        L10n.tr(
                            "settings.newMaxItemsNotice",
                            default: "New item limit: %@",
                            formatHistoryItemLimit(maxItems)
                        )
                    )
                }
                HStack {
                    Spacer()
                    Button(L10n.tr("common.cancel", default: "Cancel"), role: .cancel) { pendingCleanup = nil }
                        .keyboardShortcut(.cancelAction)
                    Button(L10n.tr("removal.confirmDelete", default: "Delete Reviewed Clips"), role: .destructive) {
                        if historyStore.deleteReviewedClips(ids: cleanup.ids, keepSaved: cleanup.keepSaved) {
                            if let retention = cleanup.retention {
                                settings.keepHistory = retention
                            }
                            if let maxItems = cleanup.maxItems {
                                settings.maxHistoryItems = maxItems
                            }
                        }
                        pendingCleanup = nil
                        refreshStorageSummary()
                    }
                }
            }
            .padding(24)
            .frame(width: 440)
        }
        .alert(L10n.tr("removal.failedTitle", default: "History Was Not Changed"), isPresented: Binding(
            get: { historyStore.removalError != nil },
            set: { if !$0 { historyStore.removalError = nil } }
        )) {
            Button(L10n.tr("action.dismiss", default: "Dismiss message")) { historyStore.removalError = nil }
        } message: {
            Text(historyStore.removalError ?? "")
        }
    }

    private func navigationRow(_ page: Page) -> some View {
        NavigationLink(value: page) {
            Label {
                Text(page.sidebarTitle)
                    .font(.system(size: 13))
                    .lineLimit(1)
            } icon: {
                Image(systemName: page.symbol)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 20, height: 20)
                    .background(page.tint.gradient, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 3.5)
        }
    }

    @ViewBuilder
    private var detail: some View {
        switch selectedPage ?? .general {
        case .general:
            general
        case .shortcuts:
            shortcuts
        case .history:
            historyAndStorage
        case .organization:
            stackAndFolders
        case .privacy:
            PrivacySettingsView(settings: settings)
        case .about:
            about
        }
    }

    private func refreshStorageSummary() {
        let rootURL = historyStore.blobStore.rootURL
        Task.detached(priority: .utility) {
            let measured = StorageUsageSummary.measure(rootURL: rootURL)
            await MainActor.run {
                storageSummary = measured
            }
        }
    }

    // MARK: - General

    private var general: some View {
        Form {
            Section(L10n.tr("settings.group.startup", default: "Startup")) {
                Toggle(L10n.tr("settings.launchAtLogin", default: "Launch at login"), isOn: Binding(
                    get: { launchAtLoginEnabled },
                    set: { enabled in
                        LaunchAtLoginManager.setEnabled(enabled)
                        settings.launchAtLogin = enabled
                        launchAtLoginEnabled = LaunchAtLoginManager.isEnabled
                    }
                ))
                .disabled(!LaunchAtLoginManager.supportsLaunchAtLogin)
                .onAppear {
                    launchAtLoginEnabled = LaunchAtLoginManager.isEnabled
                }
                .onReceive(
                    NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
                ) { _ in
                    launchAtLoginEnabled = LaunchAtLoginManager.isEnabled
                }
                if BundleInstallLocation.current.requiresMoveToApplicationsForUpdates {
                    Text(
                        L10n.tr(
                            "settings.launchAtLoginMoveHint",
                            default: "Move Paste It to your Applications folder to enable Launch at Login and automatic updates."
                        )
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }

            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.tr("action.setting", default: "Timeline primary action"))
                        .font(.callout.weight(.medium))

                    HStack(alignment: .top, spacing: 10) {
                        SettingsVisualOptionCard(
                            title: TimelinePrimaryAction.paste.title,
                            subtitle: L10n.tr("settings.pasteCardSubtitle", default: "Double-click, Return, or ⌘1–9 pastes straight into your active app."),
                            badge: L10n.tr("settings.defaultBadge", default: "Default"),
                            illustrationHeight: 78,
                            isSelected: settings.timelinePrimaryAction == .paste,
                            action: { settings.timelinePrimaryAction = .paste }
                        ) {
                            PrimaryActionSchematicView(
                                action: .paste,
                                isSelected: settings.timelinePrimaryAction == .paste
                            )
                        }

                        SettingsVisualOptionCard(
                            title: TimelinePrimaryAction.copyOnly.title,
                            subtitle: L10n.tr("settings.copyCardSubtitle", default: "Writes to the clipboard without Accessibility; press ⌘V yourself."),
                            badge: nil,
                            illustrationHeight: 78,
                            isSelected: settings.timelinePrimaryAction == .copyOnly,
                            action: { settings.timelinePrimaryAction = .copyOnly }
                        ) {
                            PrimaryActionSchematicView(
                                action: .copyOnly,
                                isSelected: settings.timelinePrimaryAction == .copyOnly
                            )
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 4)

                Toggle(
                    L10n.tr("settings.pastePlainDefault", default: "Paste as plain text by default"),
                    isOn: $settings.pasteAsPlainTextByDefault
                )

                if settings.timelinePrimaryAction == .paste && !accessibilityTrusted {
                    DirectPastePermissionView()
                }
            } header: {
                Text(L10n.tr("settings.group.pasting", default: "Pasting"))
            } footer: {
                Text(L10n.tr("action.settingDetail", default: "Double-click, Return, and ⌘1–9 use the selected action. Direct Paste is the default. ⇧Return always pastes plain text."))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }

    // MARK: - Shortcuts

    private var shortcuts: some View {
        Form {
            Section {
                shortcutRecorderRow(
                    .showTimeline,
                    title: shortcutActionTitle(.showTimeline)
                )
                shortcutRecorderRow(
                    .togglePasteStack,
                    title: shortcutActionTitle(.togglePasteStack)
                )
                shortcutRecorderRow(
                    .pastePlain,
                    title: shortcutActionTitle(.pastePlain)
                )
            } header: {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.tr("settings.shortcuts.globalHeader", default: "Global Shortcuts"))
                        Text(L10n.tr("settings.shortcuts.globalHint", default: "Click Edit to record a new shortcut combination."))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .textCase(nil)
                    }
                    Spacer()
                    if settings.hasCustomHotKeys {
                        Button(L10n.tr("settings.shortcut.resetAll", default: "Restore Defaults")) {
                            resetAllShortcuts()
                        }
                        .buttonStyle(.borderless)
                        .font(.caption)
                    }
                }
            } footer: {
                Text(L10n.tr(
                    "settings.plainTextFootnoteDynamic",
                    default: "%@ pastes once as plain text, then restores the original clipboard (Accessibility required to auto-paste). In the timeline, ⇧↩ pastes the selection as plain text.",
                    shortcutDisplayString(for: .pastePlain)
                ))
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Section {
                liveBuiltInShortcutRow(
                    L10n.tr("settings.shortcutPauseCapture", default: "Pause / Resume Capture (in menu)"),
                    binding: HotKeyBinding(keyCode: UInt16(kVK_ANSI_T), modifiers: [.shift, .command]),
                    parts: [.modifier(.shift), .modifier(.command), .keyCode(UInt16(kVK_ANSI_T), label: "T")],
                    summary: "⇧⌘T"
                )
                liveBuiltInShortcutRow(
                    L10n.tr("settings.shortcuts.quickPaste", default: "Paste Item 1–9"),
                    binding: nil,
                    parts: [.modifier(.command), .digitRange],
                    isDigitRangeChord: true,
                    summary: "⌘1–9"
                )
                liveBuiltInShortcutRow(
                    L10n.tr("settings.shortcuts.plainPasteSelected", default: "Paste Selected as Plain Text"),
                    binding: HotKeyBinding(keyCode: UInt16(kVK_Return), modifiers: [.shift]),
                    parts: [.modifier(.shift), .keyCode(UInt16(kVK_Return), label: "↩")],
                    summary: "⇧↩"
                )
                liveBuiltInShortcutRow(
                    L10n.tr("settings.shortcuts.quickPreview", default: "Quick Preview"),
                    binding: HotKeyBinding(keyCode: UInt16(kVK_Space), modifiers: []),
                    parts: [.keyCode(UInt16(kVK_Space), label: "Space")],
                    summary: "Space"
                )
                liveBuiltInShortcutRow(
                    L10n.tr("settings.shortcuts.editClip", default: "Edit Selected Clip"),
                    binding: HotKeyBinding(keyCode: UInt16(kVK_ANSI_E), modifiers: [.command]),
                    parts: [.modifier(.command), .keyCode(UInt16(kVK_ANSI_E), label: "E")],
                    summary: "⌘E"
                )
                liveBuiltInShortcutRow(
                    L10n.tr("settings.shortcuts.searchHistory", default: "Search History"),
                    binding: HotKeyBinding(keyCode: UInt16(kVK_ANSI_F), modifiers: [.command]),
                    parts: [.modifier(.command), .keyCode(UInt16(kVK_ANSI_F), label: "F")],
                    summary: "⌘F"
                )
                liveBuiltInShortcutRow(
                    L10n.tr("settings.shortcuts.undoRemoval", default: "Undo Removal"),
                    binding: HotKeyBinding(keyCode: UInt16(kVK_ANSI_Z), modifiers: [.command]),
                    parts: [.modifier(.command), .keyCode(UInt16(kVK_ANSI_Z), label: "Z")],
                    summary: "⌘Z"
                )
            } header: {
                Text(L10n.tr("settings.shortcuts.inAppHeader", default: "Timeline & Menu"))
            } footer: {
                Text(L10n.tr("settings.shortcuts.inAppFooter", default: "Built-in shortcuts for browsing, previewing, and editing clips."))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }

    private func liveBuiltInShortcutRow(
        _ title: String,
        binding: HotKeyBinding?,
        parts: [ShortcutKeyPart],
        isDigitRangeChord: Bool = false,
        summary: String
    ) -> some View {
        LabeledContent {
            LiveStaticKeyChordView(
                parts: parts,
                binding: binding,
                isDigitRangeChord: isDigitRangeChord,
                accessibilitySummary: summary
            )
        } label: {
            Text(title)
        }
    }

    private func shortcutActionTitle(_ action: GlobalHotKeyAction) -> String {
        switch action {
        case .showTimeline:
            return L10n.tr("menu.openPaste", default: "Open Paste")
        case .togglePasteStack:
            return L10n.tr("stack.open", default: "Open Paste Stack")
        case .pastePlain:
            return L10n.tr("menu.pastePlain", default: "Paste Without Formatting")
        }
    }

    private func shortcutDisplayString(for action: GlobalHotKeyAction) -> String {
        settings.hotKeyBinding(for: action)
            .displayString(layoutTranslator: HotKeyBinding.translateKeyCodeWithCurrentLayout)
    }

    private func shortcutRecorderRow(_ action: GlobalHotKeyAction, title: String) -> some View {
        ShortcutRecorderRow(
            title: title,
            binding: settings.hotKeyBinding(for: action),
            isDefault: settings.isDefaultHotKey(for: action),
            isRecording: recordingAction == action,
            errorMessage: shortcutErrors[action],
            onStartRecording: {
                recordingAction = action
                shortcutErrors[action] = nil
                appState.hotkeyManager?.setRecordingSuspended(true)
            },
            onCancelRecording: {
                if recordingAction == action {
                    cancelShortcutRecording()
                }
            },
            onRecord: { candidate in
                commitShortcut(candidate, for: action)
            },
            onReset: {
                resetShortcut(for: action)
            }
        )
    }

    private func cancelShortcutRecording() {
        guard recordingAction != nil else { return }
        recordingAction = nil
        appState.hotkeyManager?.setRecordingSuspended(false)
    }

    private func commitShortcut(_ candidate: HotKeyBinding, for action: GlobalHotKeyAction) {
        recordingAction = nil
        let result: HotKeyUpdateResult
        if let manager = appState.hotkeyManager {
            result = manager.updateBinding(candidate, for: action)
            manager.setRecordingSuspended(false)
        } else {
            if let error = HotKeyValidator.validate(candidate, for: action, existing: settings.allHotKeyBindings) {
                result = .validationFailed(error)
            } else {
                settings.setHotKeyBinding(candidate, for: action)
                result = .updated(candidate)
            }
        }
        applyHotKeyResult(result, for: action)
    }

    private func resetShortcut(for action: GlobalHotKeyAction) {
        cancelShortcutRecording()
        let result: HotKeyUpdateResult
        if let manager = appState.hotkeyManager {
            result = manager.resetBinding(for: action)
        } else {
            settings.resetHotKeyBinding(for: action)
            result = .updated(action.defaultBinding)
        }
        applyHotKeyResult(result, for: action)
    }

    private func resetAllShortcuts() {
        cancelShortcutRecording()
        if let manager = appState.hotkeyManager {
            let results = manager.resetAllBindings()
            for (action, result) in results {
                applyHotKeyResult(result, for: action)
            }
        } else {
            settings.resetAllHotKeyBindings()
            shortcutErrors.removeAll()
        }
    }

    private func applyHotKeyResult(_ result: HotKeyUpdateResult, for action: GlobalHotKeyAction) {
        switch result {
        case .updated:
            shortcutErrors.removeValue(forKey: action)
        case .validationFailed(let error):
            shortcutErrors[action] = validationErrorMessage(error)
        case .registrationFailed(let restored):
            let restoredText = restored.displayString(layoutTranslator: HotKeyBinding.translateKeyCodeWithCurrentLayout)
            shortcutErrors[action] = L10n.tr(
                "settings.shortcut.error.registerFailed",
                default: "Couldn’t register this shortcut (it may be used by macOS or another app). Kept %@.",
                restoredText
            )
        }
    }

    private func validationErrorMessage(_ error: HotKeyValidationError) -> String {
        switch error {
        case .missingModifier:
            return L10n.tr("settings.shortcut.error.missingModifier", default: "Include ⌘, ⌃, or ⌥ (or use a function key F1–F20).")
        case .unsupportedKey:
            return L10n.tr("settings.shortcut.error.unsupportedKey", default: "That key can’t be used as a global shortcut.")
        case .reservedSystemShortcut:
            return L10n.tr("settings.shortcut.error.reserved", default: "That shortcut is reserved by macOS or standard editing.")
        case .conflictsWithAction(let other):
            return L10n.tr(
                "settings.shortcut.error.conflict",
                default: "Already used by “%@”. Choose a different shortcut.",
                shortcutActionTitle(other)
            )
        }
    }

    // MARK: - History & Storage

    private var historyAndStorage: some View {
        Form {
            Section(L10n.tr("settings.tab.storage", default: "Storage")) {
                StorageTelemetrySectionView(
                    summary: storageSummary,
                    clipCount: historyStore.clips.count,
                    maxBlobMegabytes: $settings.maxBlobMegabytes,
                    onPruneNow: {
                        pendingCleanup = PendingCleanup(
                            ids: Set(historyStore.pruneCandidates().map(\.id)),
                            keepSaved: true,
                            retention: nil
                        )
                    }
                )
            }

            Section {
                Toggle(
                    L10n.tr("settings.pauseCapture", default: "Pause clipboard capture"),
                    isOn: $settings.capturePaused
                )

                Picker(L10n.tr("settings.keepHistory", default: "Keep history"), selection: Binding(
                    get: { settings.keepHistory },
                    set: { retention in
                        let ids = Set(historyStore.retentionCandidates(retention).map(\.id))
                        if ids.isEmpty { settings.keepHistory = retention }
                        else { pendingCleanup = PendingCleanup(ids: ids, keepSaved: true, retention: retention) }
                    }
                )) {
                    ForEach(AppSettings.KeepHistory.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }

                Picker(L10n.tr("settings.maxHistoryItems", default: "Max history items"), selection: Binding(
                    get: { settings.maxHistoryItems },
                    set: { newLimit in
                        let ids = Set(historyStore.maxItemsCandidates(newLimit).map(\.id))
                        if ids.isEmpty {
                            settings.maxHistoryItems = newLimit
                        } else {
                            pendingCleanup = PendingCleanup(
                                ids: ids,
                                keepSaved: true,
                                retention: nil,
                                maxItems: newLimit
                            )
                        }
                    }
                )) {
                    ForEach(historyItemLimitOptions, id: \.self) { option in
                        Text(formatHistoryItemLimit(option)).tag(option)
                    }
                }
            } header: {
                Text(L10n.tr("settings.group.history", default: "History"))
            } footer: {
                Text(L10n.tr("removal.keepSaved", default: "Pinned clips and clips in folders will be kept."))
            }

            Section(L10n.tr("settings.group.cleanup", default: "History Cleanup")) {
                LabeledContent {
                    Button(L10n.tr("removal.clearKeepSaved", default: "Clear History, Keep Pinned & Folders…"), role: .destructive) {
                        pendingCleanup = PendingCleanup(
                            ids: Set(historyStore.clearHistoryCandidates(keepSaved: true).map(\.id)),
                            keepSaved: true,
                            retention: nil
                        )
                    }
                } label: {
                    Text(L10n.tr("settings.cleanupUnsavedLabel", default: "Unsaved timeline clips"))
                        .foregroundStyle(.secondary)
                }

                LabeledContent {
                    Button(L10n.tr("settings.clearAllHistory", default: "Clear All History"), role: .destructive) {
                        pendingCleanup = PendingCleanup(
                            ids: Set(historyStore.clips.map(\.id)),
                            keepSaved: false,
                            retention: nil
                        )
                    }
                } label: {
                    Text(L10n.tr("settings.cleanupEverythingLabel", default: "Everything including Pinned & folders"))
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                DisclosureGroup(L10n.tr("settings.group.advanced", default: "Advanced")) {
                    LabeledContent(L10n.tr("settings.clipboardPolling", default: "Clipboard polling")) {
                        HStack(spacing: 6) {
                            TextField(
                                "",
                                value: Binding(
                                    get: { settings.clipboardCheckInterval },
                                    set: {
                                        settings.clipboardCheckInterval = min(
                                            2.0,
                                            max(0.2, ($0 * 20).rounded() / 20)
                                        )
                                    }
                                ),
                                format: .number.precision(.fractionLength(2))
                            )
                            .labelsHidden()
                            .multilineTextAlignment(.trailing)
                            .frame(width: 72)
                            .textFieldStyle(.roundedBorder)

                            Text(L10n.tr("settings.seconds", default: "s"))
                                .foregroundStyle(.secondary)

                            Stepper(
                                "",
                                value: $settings.clipboardCheckInterval,
                                in: 0.2...2.0,
                                step: 0.05
                            )
                            .labelsHidden()
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
    }

    // MARK: - Stack & Folders

    private var stackAndFolders: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.tr("settings.stackDirection", default: "Default paste direction"))
                        .font(.callout.weight(.medium))

                    HStack(alignment: .top, spacing: 10) {
                        SettingsVisualOptionCard(
                            title: PasteStackController.Direction.oldestFirst.title,
                            subtitle: L10n.tr("settings.stackFifoCardSubtitle", default: "Pastes in the order you copied — ideal for filling multi-field forms."),
                            badge: "FIFO",
                            isSelected: settings.pasteStackDefaultDirection == .oldestFirst,
                            action: {
                                settings.pasteStackDefaultDirection = .oldestFirst
                                appState.pasteStackController?.direction = .oldestFirst
                            }
                        ) {
                            StackDirectionSchematicView(
                                isFIFO: true,
                                isSelected: settings.pasteStackDefaultDirection == .oldestFirst
                            )
                        }

                        SettingsVisualOptionCard(
                            title: PasteStackController.Direction.newestFirst.title,
                            subtitle: L10n.tr("settings.stackLifoCardSubtitle", default: "Pastes your most recent copy first, stepping backward through the stack."),
                            badge: "LIFO",
                            isSelected: settings.pasteStackDefaultDirection == .newestFirst,
                            action: {
                                settings.pasteStackDefaultDirection = .newestFirst
                                appState.pasteStackController?.direction = .newestFirst
                            }
                        ) {
                            StackDirectionSchematicView(
                                isFIFO: false,
                                isSelected: settings.pasteStackDefaultDirection == .newestFirst
                            )
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 4)

                LabeledContent {
                    ShortcutKeyChordDisplay(binding: settings.hotKeyBinding(for: .togglePasteStack), liveHighlight: true)
                } label: {
                    Text(L10n.tr("stack.open", default: "Open Paste Stack"))
                }
            } header: {
                Text(L10n.tr("settings.tab.stack", default: "Stack"))
            } footer: {
                Text(L10n.tr(
                    "settings.stackFootnoteDynamic",
                    default: "%@ opens or closes Paste Stack. While the stack has items, ⌘V in any app pastes the next one (Accessibility required). Runtime controls live in the Stack panel and the ⋯ menu.",
                    shortcutDisplayString(for: .togglePasteStack)
                ))
            }

            FoldersSettingsSectionContent(historyStore: historyStore)
        }
        .formStyle(.grouped)
    }

    private var historyItemLimitOptions: [Int] {
        var values = Set(HistoryItemLimitPreset.allCases.map(\.count))
        if settings.maxHistoryItems > 0 {
            values.insert(settings.maxHistoryItems)
        }
        // Keep `0` (Unlimited) first, followed by ascending numeric caps.
        return [0] + values.filter { $0 > 0 }.sorted()
    }

    private func formatHistoryItemLimit(_ limit: Int) -> String {
        if limit <= 0 {
            return L10n.tr("settings.unlimitedByStorage", default: "Unlimited (by storage limit)")
        }
        return NumberFormatter.localizedString(from: NSNumber(value: limit), number: .decimal)
    }

    // MARK: - About

    static let githubRepositoryURL = URL(string: "https://github.com/yipeng-git/paste-it")

    private var shortVersionString: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
    }

    private var about: some View {
        Form {
            Section {
                HStack(alignment: .center, spacing: 14) {
                    Image(nsImage: NSApplication.shared.applicationIconImage)
                        .resizable()
                        .frame(width: 56, height: 56)
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("Paste It")
                                .font(.title2.bold())

                            Text(shortVersionString)
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Color.primary.opacity(0.06), in: Capsule())
                        }

                        Text(L10n.tr("settings.aboutBlurb", default: "Paste It is a local-first clipboard manager. History stays on this Mac."))
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.vertical, 6)

                HStack(alignment: .center, spacing: 12) {
                    GitHubMarkShape()
                        .fill(Color.primary.opacity(0.85))
                        .frame(width: 15, height: 15)
                        .frame(width: 28, height: 28)
                        .background(
                            Color.primary.opacity(0.06),
                            in: RoundedRectangle(cornerRadius: 7, style: .continuous)
                        )
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.tr("settings.githubTitle", default: "Open Source on GitHub"))
                            .font(.callout.weight(.medium))

                        Text(L10n.tr("settings.githubSubtitle", default: "MIT License · Star the repo or report an issue"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 8)

                    if let githubURL = Self.githubRepositoryURL {
                        Button {
                            NSWorkspace.shared.open(githubURL)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(.orange)
                                Text(L10n.tr("settings.starOnGitHub", default: "Star on GitHub"))
                            }
                        }
                        .help(githubURL.absoluteString)
                    }
                }
                .padding(.vertical, 2)
            }

            Section(L10n.tr("settings.group.help", default: "Help")) {
                HStack(alignment: .top, spacing: 12) {
                    AboutGuideCardView(
                        symbol: "keyboard.fill",
                        tint: .blue,
                        badge: L10n.tr("settings.guidePracticeBadge", default: "Hands-on"),
                        title: L10n.tr("settings.guidePracticeTitle", default: "Hands-On Practice"),
                        subtitle: L10n.tr(
                            "settings.guidePracticeSubtitleDynamic",
                            default: "Try copying, opening with %@, and pasting into a live practice box.",
                            shortcutDisplayString(for: .showTimeline)
                        )
                    ) {
                        OnboardingWindowController.shared.show(
                            settings: settings,
                            flow: .install,
                            source: "settings"
                        )
                    }

                    AboutGuideCardView(
                        symbol: "sparkles.rectangle.stack.fill",
                        tint: .indigo,
                        badge: L10n.tr("settings.guideLabBadge", default: "4 Skills"),
                        title: L10n.tr("settings.guideTourTitle", default: "Power Features Lab"),
                        subtitle: L10n.tr("settings.guideLabSubtitle", default: "Hands-on playground for Space preview, inline editing, multi-select, and Paste Stack.")
                    ) {
                        OnboardingWindowController.shared.show(
                            settings: settings,
                            flow: .guide,
                            source: "settings"
                        )
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 4)
            }

            Section(L10n.tr("settings.group.updates", default: "Updates")) {
                LabeledContent {
                    Button(L10n.tr("menu.checkUpdates", default: "Check for Updates…")) {
                        updateChecker.checkForUpdates(source: "settings")
                    }
                    .disabled(!updateChecker.canCheckForUpdates)
                } label: {
                    HStack(spacing: 6) {
                        Text(L10n.tr("settings.versionLabel", default: "Version"))
                        Text(shortVersionString)
                            .font(.callout.monospaced())
                            .foregroundStyle(.secondary)
                    }
                }

                let updatesBlockedByInstallLocation = BundleInstallLocation.current.requiresMoveToApplicationsForUpdates
                Toggle(
                    L10n.tr("settings.automaticallyCheckUpdates", default: "Automatically check for updates"),
                    isOn: $updateChecker.automaticallyChecksForUpdates
                )
                .disabled(updatesBlockedByInstallLocation)
                Toggle(
                    L10n.tr("settings.automaticallyDownloadUpdates", default: "Automatically download updates"),
                    isOn: $updateChecker.automaticallyDownloadsUpdates
                )
                .disabled(updatesBlockedByInstallLocation || !updateChecker.automaticallyChecksForUpdates)
                Text(
                    updatesBlockedByInstallLocation
                        ? L10n.tr(
                            "settings.launchAtLoginMoveHint",
                            default: "Move Paste It to your Applications folder to enable Launch at Login and automatic updates."
                        )
                        : L10n.tr(
                            "settings.automaticUpdatesHelp",
                            default: "Updates download in the background. When an update is ready, you’ll be asked to restart Paste It. You can also install when you quit."
                        )
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
