import SwiftUI
import PasteItCore

/// Leading toolbar control: unified type, date, and source-app filter.
/// Inactive = icon only; active = removable glass chip(s) per active facet.
struct TimelineFilterButton: View {
    @ObservedObject var appState: AppState
    @State private var isPresented = false
    /// Filled after the popover paints (single-pass scan); nil while loading.
    @State private var filterCounts: [FilterCategory: Int]?
    @State private var countsTask: Task<Void, Never>?

    private var hasTypeFilter: Bool { appState.selectedFilter != .all }
    private var hasDateFilter: Bool { appState.selectedDateFilter != .all }
    private var hasSourceFilter: Bool { appState.selectedSourceApp != nil }
    private var activeFacetCount: Int {
        (hasTypeFilter ? 1 : 0) + (hasDateFilter ? 1 : 0) + (hasSourceFilter ? 1 : 0)
    }

    var body: some View {
        HStack(spacing: 6) {
            if activeFacetCount == 0 {
                Button {
                    appState.dismissPreview()
                    isPresented.toggle()
                } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                        .font(.system(size: 13, weight: .semibold))
                        .frame(width: 28, height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .pasteItControlGlass()
                .help(L10n.tr("filter.byType", default: "Filter by type"))
            } else {
                if hasTypeFilter {
                    filterChip(
                        systemImage: appState.selectedFilter.systemImage,
                        label: "\(appState.selectedFilter.title) · \(appState.visibleClips.count)",
                        clearHelp: L10n.tr("filter.clear", default: "Clear type filter"),
                        onClear: { appState.setFilter(.all) }
                    )
                }
                if hasDateFilter {
                    filterChip(
                        systemImage: "calendar",
                        label: appState.selectedDateFilter.title,
                        clearHelp: L10n.tr("filter.clearDate", default: "Clear date filter"),
                        onClear: { appState.setDateFilter(.all) }
                    )
                }
                if let app = appState.selectedSourceApp {
                    filterChip(
                        systemImage: "app",
                        label: app,
                        maxLabelWidth: 100,
                        clearHelp: L10n.tr("filter.clearSource", default: "Clear app filter"),
                        onClear: { appState.setSourceApp(nil) }
                    )
                }
            }
        }
        .animation(.easeOut(duration: 0.15), value: activeFacetCount)
        .animation(.easeOut(duration: 0.15), value: appState.selectedFilter)
        .animation(.easeOut(duration: 0.15), value: appState.selectedDateFilter)
        .animation(.easeOut(duration: 0.15), value: appState.selectedSourceApp)
        .animation(.easeOut(duration: 0.15), value: appState.visibleClips.count)
        .popover(isPresented: $isPresented, arrowEdge: .bottom) {
            filterMenu
        }
        .onReceive(appState.historyStore.changes) { _ in
            if isPresented { scheduleFilterCounts() }
        }
        .onChange(of: appState.searchHighlight) { _, _ in
            if isPresented { scheduleFilterCounts() }
        }
        .onChange(of: appState.selectedTab) { _, _ in
            if isPresented { scheduleFilterCounts() }
        }
        .onChange(of: appState.selectedDateFilter) { _, _ in
            if isPresented { scheduleFilterCounts() }
        }
        .onChange(of: appState.selectedSourceApp) { _, _ in
            if isPresented { scheduleFilterCounts() }
        }
        .onChange(of: isPresented) { _, presented in
            if presented {
                scheduleFilterCounts()
            } else {
                countsTask?.cancel()
                countsTask = nil
                filterCounts = nil
            }
        }
    }

    private func filterChip(
        systemImage: String,
        label: String,
        maxLabelWidth: CGFloat? = nil,
        clearHelp: String,
        onClear: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 0) {
            Button {
                appState.dismissPreview()
                isPresented.toggle()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: systemImage)
                        .font(.system(size: 12, weight: .semibold))
                        .frame(height: 28)
                    Text(label)
                        .font(.system(size: 11, weight: .bold))
                        .monospacedDigit()
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: maxLabelWidth)
                }
                .padding(.leading, 8)
                .padding(.trailing, 4)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button(action: onClear) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .frame(width: 22, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(clearHelp)
            .padding(.trailing, 4)
        }
        .foregroundStyle(Color.accentColor)
        .pasteItControlGlass()
    }

    private var filterMenu: some View {
        let sourceApps = appState.availableSourceApps
        return VStack(alignment: .leading, spacing: 2) {
            sectionHeader(L10n.tr("filter.byType", default: "Filter by type"))

            ForEach(FilterCategory.menuItems) { category in
                let isSelected = appState.selectedFilter == category
                menuRow(
                    icon: category.systemImage,
                    title: category.title,
                    trailingCount: countLabel(for: category),
                    isSelected: isSelected
                ) {
                    appState.setFilter(category)
                    isPresented = false
                }
            }

            Divider()
                .padding(.vertical, 4)
                .padding(.horizontal, 8)

            sectionHeader(L10n.tr("filter.date.header", default: "Filter by date"))

            ForEach(DateFilterOption.menuItems) { option in
                let isSelected = appState.selectedDateFilter == option
                menuRow(
                    icon: option == .all ? "clock" : "calendar",
                    title: option.title,
                    trailingCount: nil,
                    isSelected: isSelected
                ) {
                    appState.setDateFilter(option)
                    isPresented = false
                }
            }

            if !sourceApps.isEmpty {
                Divider()
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)

                sectionHeader(L10n.tr("filter.source.header", default: "Filter by app"))

                if sourceApps.count > 5 {
                    ScrollView {
                        sourceAppRows(sourceApps)
                    }
                    .frame(maxHeight: 150)
                } else {
                    sourceAppRows(sourceApps)
                }
            }

            if activeFacetCount >= 2 {
                Divider()
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)

                Button {
                    appState.clearAllFilters()
                    isPresented = false
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 12))
                            .frame(width: 16)
                        Text(L10n.tr("filter.clearAll", default: "Clear all filters"))
                            .font(.system(size: 13, weight: .medium))
                        Spacer(minLength: 0)
                    }
                    .foregroundStyle(Color.accentColor)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
            }
        }
        .padding(.bottom, 6)
        .frame(width: 240)
    }

    @ViewBuilder
    private func sourceAppRows(_ apps: [String]) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            menuRow(
                icon: "square.grid.2x2",
                title: L10n.tr("filter.source.all", default: "All apps"),
                trailingCount: nil,
                isSelected: appState.selectedSourceApp == nil
            ) {
                appState.setSourceApp(nil)
                isPresented = false
            }

            ForEach(apps, id: \.self) { appName in
                menuRow(
                    icon: "app",
                    title: appName,
                    trailingCount: nil,
                    isSelected: appState.selectedSourceApp == appName
                ) {
                    appState.setSourceApp(appName)
                    isPresented = false
                }
            }
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 10)
            .padding(.top, 8)
            .padding(.bottom, 4)
    }

    private func menuRow(
        icon: String,
        title: String,
        trailingCount: String?,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .fontWeight(isSelected ? .bold : .regular)
                    .frame(width: 16)
                Text(title)
                    .font(.system(size: 13))
                    .fontWeight(isSelected ? .bold : .regular)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Spacer(minLength: 12)
                if let trailingCount {
                    Text(trailingCount)
                        .font(.system(size: 11, weight: .medium).monospacedDigit())
                        .foregroundStyle(.secondary)
                        .frame(minWidth: 28, alignment: .trailing)
                }
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color.accentColor)
                        .frame(width: 12)
                } else {
                    Color.clear.frame(width: 12)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background {
            pasteItMenuRowHighlight(isSelected: isSelected)
        }
    }

    private func countLabel(for category: FilterCategory) -> String {
        guard let filterCounts, let count = filterCounts[category] else { return "—" }
        return "\(count)"
    }

    /// Paint the menu first, then fill counts in one pass on the next turn.
    private func scheduleFilterCounts() {
        filterCounts = nil
        countsTask?.cancel()
        countsTask = Task { @MainActor in
            await Task.yield()
            guard !Task.isCancelled else { return }
            let counts = await appState.countsMatchingAllFilters()
            guard !Task.isCancelled else { return }
            filterCounts = counts
        }
    }
}
