import Foundation

/// User-facing timeline date filter options (mirrors `date:` query operators).
public enum DateFilterOption: String, CaseIterable, Identifiable, Sendable, Codable {
    case all
    case today
    case week
    case month

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .all: return L10n.tr("filter.date.all", default: "Any time")
        case .today: return L10n.tr("filter.date.today", default: "Today")
        case .week: return L10n.tr("filter.date.week", default: "Past 7 days")
        case .month: return L10n.tr("filter.date.month", default: "Past 30 days")
        }
    }

    public static var menuItems: [DateFilterOption] {
        [.all, .today, .week, .month]
    }

    public func dateRange(now: Date = Date(), calendar: Calendar = .current) -> ClosedRange<Date>? {
        switch self {
        case .all:
            return nil
        case .today:
            return calendar.startOfDay(for: now)...now
        case .week:
            guard let start = calendar.date(byAdding: .day, value: -7, to: now) else { return nil }
            return start...now
        case .month:
            guard let start = calendar.date(byAdding: .month, value: -1, to: now) else { return nil }
            return start...now
        }
    }

    public static func from(dateToken: String) -> DateFilterOption? {
        switch dateToken.lowercased() {
        case "all", "any":
            return .all
        case "today":
            return .today
        case "week":
            return .week
        case "month":
            return .month
        default:
            return nil
        }
    }
}

public struct SearchQuery: Sendable {
    public let terms: [String]
    public let filterCategory: FilterCategory?
    public let app: String?
    public let dateRange: ClosedRange<Date>?

    public init(rawValue: String) {
        var terms: [String] = []
        var filterCategory: FilterCategory?
        var app: String?
        var dateRange: ClosedRange<Date>?

        for token in rawValue.split(separator: " ").map(String.init) {
            if token.hasPrefix("type:") {
                let value = String(token.dropFirst("type:".count)).lowercased()
                filterCategory = FilterCategory.from(typeToken: value)
            } else if token.hasPrefix("app:") {
                app = String(token.dropFirst("app:".count))
            } else if token.hasPrefix("date:") {
                let value = String(token.dropFirst("date:".count))
                dateRange = DateFilterOption.from(dateToken: value)?.dateRange()
            } else {
                terms.append(token)
            }
        }

        self.terms = terms
        self.filterCategory = filterCategory
        self.app = app
        self.dateRange = dateRange
    }

    /// Drops `type:` tokens so the filter pill owns type state.
    public static func strippingTypeTokens(from raw: String) -> String {
        strippingTokens(withPrefix: "type:", from: raw)
    }

    /// Drops `date:` tokens so the filter pill owns date state.
    public static func strippingDateTokens(from raw: String) -> String {
        strippingTokens(withPrefix: "date:", from: raw)
    }

    /// Drops `app:` tokens so the filter pill owns source-app state.
    public static func strippingAppTokens(from raw: String) -> String {
        strippingTokens(withPrefix: "app:", from: raw)
    }

    private static func strippingTokens(withPrefix prefix: String, from raw: String) -> String {
        raw.split(separator: " ")
            .map(String.init)
            .filter { !$0.lowercased().hasPrefix(prefix) }
            .joined(separator: " ")
    }
}
