import Foundation

/// Describes the active search/filter scope and available recovery actions when zero clips match.
public struct SearchEmptyStateModel: Equatable, Sendable {
    public let scopeSummary: String?
    public let canSearchAllHistory: Bool
    public let canClearFilters: Bool
    public let canClearSearch: Bool

    public init(
        hasQuery: Bool,
        isOnAllHistoryTab: Bool,
        tabDisplayName: String?,
        selectedFilter: FilterCategory,
        selectedDateFilter: DateFilterOption,
        selectedSourceApp: String?
    ) {
        let hasActiveFilters = selectedFilter != .all
            || selectedDateFilter != .all
            || selectedSourceApp != nil

        var parts: [String] = []
        if !isOnAllHistoryTab, let tabDisplayName, !tabDisplayName.isEmpty {
            parts.append(tabDisplayName)
        }
        if selectedFilter != .all {
            parts.append(selectedFilter.title)
        }
        if selectedDateFilter != .all {
            parts.append(selectedDateFilter.title)
        }
        if let selectedSourceApp, !selectedSourceApp.isEmpty {
            parts.append(selectedSourceApp)
        }

        self.scopeSummary = parts.isEmpty ? nil : parts.joined(separator: " · ")
        self.canSearchAllHistory = !isOnAllHistoryTab && (hasQuery || hasActiveFilters)
        self.canClearFilters = hasActiveFilters
        self.canClearSearch = hasQuery
    }
}
