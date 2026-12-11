import SwiftUI
import PasteItCore

struct FoldersSettingsView: View {
    @ObservedObject var historyStore: HistoryStore

    var body: some View {
        Form {
            FoldersSettingsSectionContent(historyStore: historyStore)
        }
        .formStyle(.grouped)
    }
}

/// Embeddable grouped Form sections for Pinned and custom Folders inside `Stack & Folders`.
struct FoldersSettingsSectionContent: View {
    @ObservedObject var historyStore: HistoryStore

    @State private var isShowingAddSheet = false
    @State private var newFolderName = ""
    @State private var renameTarget: Pinboard?
    @State private var renameName = ""

    var body: some View {
        Section {
            // Live miniature preview of how tabs appear on the Timeline bar
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.tr("folders.previewLabel", default: "Timeline Tabs Preview"))
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        previewCapsule(
                            title: L10n.tr("tab.default", default: "Default"),
                            symbol: nil,
                            count: nil,
                            isPrimary: true
                        )
                        previewCapsule(
                            title: L10n.tr("tab.pinned", default: "Pinned"),
                            symbol: "pin.fill",
                            count: historyStore.pinnedPinboard.itemIDs.count,
                            isPrimary: false
                        )
                        ForEach(historyStore.customFolders) { folder in
                            previewCapsule(
                                title: folder.name,
                                symbol: "folder.fill",
                                count: folder.itemIDs.count,
                                isPrimary: false
                            )
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
            .padding(.vertical, 2)

            // Built-in Pinned row
            HStack(spacing: 10) {
                Image(systemName: "pin.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.orange)
                    .frame(width: 24, height: 24)
                    .background(Color.orange.opacity(0.14), in: RoundedRectangle(cornerRadius: 6, style: .continuous))

                VStack(alignment: .leading, spacing: 1) {
                    Text(L10n.tr("tab.pinned", default: "Pinned"))
                        .font(.body.weight(.medium))
                    Text(L10n.tr("folders.pinnedSubtitle", default: "Built-in tab · Pin or unpin from any clip"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                countBadge(historyStore.pinnedPinboard.itemIDs.count)
            }
            .padding(.vertical, 2)

            // Custom folders
            if historyStore.customFolders.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "folder.badge.plus")
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                        .frame(width: 24, height: 24)

                    Text(L10n.tr("folders.noCustom", default: "No custom folders"))
                        .foregroundStyle(.secondary)

                    Spacer()
                }
                .padding(.vertical, 4)
            } else {
                ForEach(historyStore.customFolders) { folder in
                    HStack(spacing: 10) {
                        Image(systemName: "folder.fill")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(Color.accentColor)
                            .frame(width: 24, height: 24)
                            .background(Color.accentColor.opacity(0.13), in: RoundedRectangle(cornerRadius: 6, style: .continuous))

                        Text(folder.name)
                            .lineLimit(1)

                        Spacer()

                        countBadge(folder.itemIDs.count)

                        Button {
                            beginRename(folder)
                        } label: {
                            Image(systemName: "pencil")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.secondary)
                                .frame(width: 24, height: 24)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.borderless)
                        .help(L10n.tr("folders.renameHelp", default: "Rename Folder"))

                        Button(role: .destructive) {
                            _ = historyStore.deleteCustomFolder(folder)
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.secondary)
                                .frame(width: 24, height: 24)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.borderless)
                        .help(L10n.tr("folders.deleteHelp", default: "Delete Folder"))
                    }
                    .padding(.vertical, 1)
                    .contextMenu {
                        Button(L10n.tr("folders.rename", default: "Rename…")) {
                            beginRename(folder)
                        }
                        Button(L10n.tr("common.delete", default: "Delete"), role: .destructive) {
                            _ = historyStore.deleteCustomFolder(folder)
                        }
                    }
                }
            }

            // Footer action bar inside section
            HStack {
                Text(
                    L10n.tr(
                        "folders.quotaCount",
                        default: "%lld of %lld custom folders used",
                        historyStore.customFolders.count,
                        HistoryStore.maxCustomFolders
                    )
                )
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()

                Spacer()

                Button {
                    newFolderName = ""
                    isShowingAddSheet = true
                } label: {
                    Label(L10n.tr("folders.addHelp", default: "Add Folder"), systemImage: "plus")
                }
                .controlSize(.small)
                .disabled(!historyStore.canCreateCustomFolder)
            }
            .padding(.top, 2)
        } header: {
            Text(L10n.tr("settings.tab.folders", default: "Folders"))
        } footer: {
            Text(
                L10n.tr(
                    "folders.footer",
                    default: "Create up to %lld custom folders. They appear as tabs next to Default and Pinned. Clips in folders are kept when history is pruned.",
                    HistoryStore.maxCustomFolders
                )
            )
        }
        .sheet(isPresented: $isShowingAddSheet) {
            FolderNameSheet(
                title: L10n.tr("timeline.newFolder", default: "New Folder"),
                name: $newFolderName,
                confirmTitle: L10n.tr("common.create", default: "Create"),
                onConfirm: {
                    if historyStore.createCustomFolder(name: newFolderName) != nil {
                        isShowingAddSheet = false
                        newFolderName = ""
                    }
                },
                onCancel: {
                    isShowingAddSheet = false
                    newFolderName = ""
                }
            )
        }
        .sheet(item: $renameTarget) { folder in
            FolderNameSheet(
                title: L10n.tr("folders.renameTitle", default: "Rename Folder"),
                name: $renameName,
                confirmTitle: L10n.tr("folders.renameConfirm", default: "Rename"),
                onConfirm: {
                    if historyStore.renameCustomFolder(folder, name: renameName) {
                        renameTarget = nil
                        renameName = ""
                    }
                },
                onCancel: {
                    renameTarget = nil
                    renameName = ""
                }
            )
        }
    }

    private func previewCapsule(title: String, symbol: String?, count: Int?, isPrimary: Bool) -> some View {
        HStack(spacing: 4) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 9.5, weight: .semibold))
                    .foregroundStyle(isPrimary ? .primary : .secondary)
            }
            Text(title)
                .font(.caption.weight(isPrimary ? .semibold : .medium))
                .foregroundStyle(isPrimary ? .primary : .secondary)
                .lineLimit(1)
            if let count {
                Text("\(count)")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(isPrimary ? Color.primary.opacity(0.11) : Color.primary.opacity(0.05))
        )
        .overlay {
            Capsule()
                .stroke(Color.primary.opacity(isPrimary ? 0.16 : 0.08), lineWidth: 0.8)
        }
    }

    private func countBadge(_ count: Int) -> some View {
        Text("\(count)")
            .font(.caption.monospacedDigit().weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(Color.primary.opacity(0.06), in: Capsule())
    }

    private func beginRename(_ folder: Pinboard) {
        renameName = folder.name
        renameTarget = folder
    }
}

private struct FolderNameSheet: View {
    let title: String
    @Binding var name: String
    let confirmTitle: String
    let onConfirm: () -> Void
    let onCancel: () -> Void

    private var canConfirm: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)
            TextField(L10n.tr("folders.namePlaceholder", default: "Folder name"), text: $name)
                .textFieldStyle(.roundedBorder)
                .onSubmit {
                    if canConfirm { onConfirm() }
                }
            HStack {
                Spacer()
                Button(L10n.tr("common.cancel", default: "Cancel"), action: onCancel)
                    .keyboardShortcut(.cancelAction)
                Button(confirmTitle, action: onConfirm)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!canConfirm)
            }
        }
        .padding(20)
        .frame(width: 320)
    }
}
