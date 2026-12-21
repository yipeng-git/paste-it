import Foundation
import Testing
@testable import PasteItCore

@Suite("Panel session analytics diagnostics")
struct PanelSessionAnalyticsStateTests {
    @Test func fullStagedSessionCapturesCloseReasonAndCounters() {
        var tracker = PanelSessionTracker()
        let openTime = Date(timeIntervalSince1970: 1_700_000_000)
        let closeTime = openTime.addingTimeInterval(4.5)

        #expect(tracker.begin(sessionID: "sess-1", source: "hotkey", openedAt: openTime) == true)
        #expect(tracker.begin(sessionID: "sess-2", source: "menu", openedAt: openTime) == false)

        tracker.noteCardClick()
        tracker.notePreview()
        tracker.noteEditStarted()
        tracker.noteEditSaved()
        tracker.noteSearch(resultCount: 0)
        tracker.noteSearch(resultCount: 3)
        tracker.noteStage()

        let result = tracker.end(reason: .staged, closedAt: closeTime)
        #expect(result != nil)
        #expect(result?.closed.sessionID == "sess-1")
        #expect(result?.closed.durationMS == 4_500)
        #expect(result?.closed.didStage == true)
        #expect(result?.closed.closeReason == .staged)
        #expect(result?.closed.didPreview == true)
        #expect(result?.closed.didClickCard == true)

        #expect(result?.summary.sessionID == "sess-1")
        #expect(result?.summary.opens == 1)
        #expect(result?.summary.stages == 1)
        #expect(result?.summary.searches == 2)
        #expect(result?.summary.searchHadZeroResults == true)
        #expect(result?.summary.previews == 1)
        #expect(result?.summary.editsStarted == 1)
        #expect(result?.summary.editsSaved == 1)
    }

    @Test func emptyOpenReasonsAndResetsAcrossSessions() {
        let reasons: [PanelCloseReason] = [.escape, .outsideClick, .hotkeyToggle, .appDeactivate]
        var tracker = PanelSessionTracker()

        for (index, reason) in reasons.enumerated() {
            let start = Date(timeIntervalSince1970: 1_700_000_100 + Double(index * 10))
            #expect(tracker.begin(sessionID: "empty-\(index)", source: "status_item", openedAt: start) == true)
            if reason == .escape {
                tracker.notePreview()
                tracker.noteEditStarted()
            } else if reason == .outsideClick {
                tracker.noteCardClick()
            }
            let result = tracker.end(reason: reason, closedAt: start.addingTimeInterval(1.2))
            #expect(result?.closed.didStage == false)
            #expect(result?.closed.closeReason == reason)
            #expect(result?.closed.didPreview == (reason == .escape))
            #expect(result?.closed.didClickCard == (reason == .outsideClick))
            #expect(result?.summary.previews == (reason == .escape ? 1 : 0))
            #expect(result?.summary.editsStarted == (reason == .escape ? 1 : 0))
            #expect(result?.summary.editsSaved == 0)
            #expect(tracker.isOpen == false)
        }
    }

    @Test func eventsWhileClosedAreIgnored() {
        var tracker = PanelSessionTracker()
        tracker.noteCardClick()
        tracker.notePreview()
        tracker.noteEditStarted()
        tracker.noteEditSaved()
        tracker.noteSearch(resultCount: 0)
        tracker.noteStage()

        #expect(tracker.end(reason: .escape, closedAt: Date()) == nil)

        let start = Date(timeIntervalSince1970: 1_700_000_500)
        #expect(tracker.begin(sessionID: "fresh", source: "hotkey", openedAt: start) == true)
        let result = tracker.end(reason: .hotkeyToggle, closedAt: start.addingTimeInterval(0.2))
        #expect(result?.closed.didStage == false)
        #expect(result?.closed.didPreview == false)
        #expect(result?.closed.didClickCard == false)
        #expect(result?.summary.stages == 0)
        #expect(result?.summary.searches == 0)
        #expect(result?.summary.searchHadZeroResults == false)
        #expect(result?.summary.previews == 0)
        #expect(result?.summary.editsStarted == 0)
        #expect(result?.summary.editsSaved == 0)
    }
}
