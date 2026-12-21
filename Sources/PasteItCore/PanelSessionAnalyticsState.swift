import Foundation

/// Low-cardinality reason explaining how a timeline panel session closed.
public enum PanelCloseReason: String, Equatable, Sendable {
    case staged
    case escape
    case outsideClick = "outside_click"
    case hotkeyToggle = "hotkey_toggle"
    case appDeactivate = "app_deactivate"
}

/// Metadata emitted on `panel_closed`.
public struct PanelClosedMetrics: Equatable, Sendable {
    public let sessionID: String
    public let durationMS: Int
    public let didStage: Bool
    public let closeReason: PanelCloseReason
    public let didPreview: Bool
    public let didClickCard: Bool
}

/// Aggregate interaction counters emitted on `session_summary`.
public struct PanelSessionSummaryMetrics: Equatable, Sendable {
    public let sessionID: String
    public let opens: Int
    public let stages: Int
    public let searches: Int
    public let searchHadZeroResults: Bool
    public let previews: Int
    public let editsStarted: Int
    public let editsSaved: Int
}

/// Tracks a single timeline panel open→close session in memory (privacy-safe metadata only).
public struct PanelSessionTracker: Equatable, Sendable {
    public private(set) var isOpen = false
    public private(set) var sessionID: String?
    public private(set) var source: String?
    public private(set) var openedAt: Date?
    public private(set) var stages = 0
    public private(set) var searches = 0
    public private(set) var searchHadZeroResults = false
    public private(set) var didClickCard = false
    public private(set) var previews = 0
    public private(set) var editsStarted = 0
    public private(set) var editsSaved = 0

    public init() {}

    @discardableResult
    public mutating func begin(sessionID: String, source: String, openedAt: Date) -> Bool {
        guard !isOpen else { return false }
        self = PanelSessionTracker()
        isOpen = true
        self.sessionID = sessionID
        self.source = source
        self.openedAt = openedAt
        return true
    }

    public mutating func noteStage() {
        guard isOpen else { return }
        stages += 1
    }

    public mutating func noteSearch(resultCount: Int) {
        guard isOpen else { return }
        searches += 1
        if resultCount == 0 {
            searchHadZeroResults = true
        }
    }

    public mutating func noteCardClick() {
        guard isOpen else { return }
        didClickCard = true
    }

    public mutating func notePreview() {
        guard isOpen else { return }
        previews += 1
    }

    public mutating func noteEditStarted() {
        guard isOpen else { return }
        editsStarted += 1
    }

    public mutating func noteEditSaved() {
        guard isOpen else { return }
        editsSaved += 1
    }

    public mutating func end(
        reason: PanelCloseReason,
        closedAt: Date
    ) -> (closed: PanelClosedMetrics, summary: PanelSessionSummaryMetrics)? {
        guard isOpen, let sessionID, let openedAt else {
            self = PanelSessionTracker()
            return nil
        }
        let durationMS = max(0, Int(closedAt.timeIntervalSince(openedAt) * 1000))
        let closed = PanelClosedMetrics(
            sessionID: sessionID,
            durationMS: durationMS,
            didStage: stages > 0,
            closeReason: reason,
            didPreview: previews > 0,
            didClickCard: didClickCard
        )
        let summary = PanelSessionSummaryMetrics(
            sessionID: sessionID,
            opens: 1,
            stages: stages,
            searches: searches,
            searchHadZeroResults: searchHadZeroResults,
            previews: previews,
            editsStarted: editsStarted,
            editsSaved: editsSaved
        )
        self = PanelSessionTracker()
        return (closed: closed, summary: summary)
    }
}
