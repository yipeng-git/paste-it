import Combine
import Foundation
import Testing
@testable import PasteIt
import PasteItCore

@MainActor
@Suite("Timeline state integration", .serialized)
struct TimelineStateTests {
    private func fixture(count: Int = 40) -> (HistoryStore, AppState) {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("PasteItEphemeral-Tests-\(UUID())")
        let settings = AppSettings()
        let store = HistoryStore(ephemeralBlobRoot: root, settings: settings)
        for n in 0..<count {
            store.context.insert(ClipItem(createdAt: Date(timeIntervalSince1970: Double(n)),
                title: "Synthetic \(n)", plainText: "Synthetic \(n)", primaryType: .text,
                pasteboardTypes: ["public.utf8-plain-text"], contentHash: "synthetic-\(n)"))
        }
        store.refresh()
        return (store, AppState(settings: settings, historyStore: store, searchService: SearchService()))
    }

    private func settleNotifications() async {
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
    }

    @Test func promotionCoalescesMultipleArrayMutations() async throws {
        let (store, _) = fixture()
        defer { store.destroyEphemeralFiles() }
        await settleNotifications()
        var notifications = 0
        let token = store.changes.sink { _ in notifications += 1 }
        let item = try #require(store.clips.last)
        store.promoteToFront(item)
        await settleNotifications()
        #expect(notifications == 1)
        #expect(store.clips.first?.id == item.id)
        token.cancel()
    }

    @Test func tabPublishesCompleteResultsAndRapidSearchKeepsNewestRequest() async throws {
        let (store, state) = fixture()
        defer { store.destroyEphemeralFiles() }
        let board = store.pinnedPinboard
        for item in store.clips { store.pin(item, to: board) }
        await settleNotifications()
        var publications = 0
        let token = state.$visibleClips.dropFirst().sink { _ in publications += 1 }
        state.selectedTab = .pinned
        await state.awaitSearchResults()
        #expect(state.visibleClips.count == 40)
        #expect(publications <= 2)
        state.setQueryFromExternal("no match")
        state.setQueryFromExternal("Synthetic 39")
        await state.awaitSearchResults()
        #expect(state.visibleClips.map(\.plainText) == ["Synthetic 39"])
        state.clearSearch()
        await state.awaitSearchResults()
        #expect(state.visibleClips.count == 40)
        token.cancel()
    }

    @Test func keyboardSelectionMovesInDisplayOrderAndStopsAtTheEnds() throws {
        let (store, state) = fixture(count: 12)
        defer { store.destroyEphemeralFiles() }
        let ids = state.visibleClips.map(\.id)
        try #require(ids.count == 12)
        var scrollTargets: [UUID] = []
        let token = state.keyboardSelectionScrollRequests.sink { scrollTargets.append($0) }
        defer { token.cancel() }

        state.selectFirst()
        state.moveTimelineSelection(.previous)
        #expect(state.selectedClipID == ids.first)
        #expect(scrollTargets.isEmpty)

        state.toggleMultiSelect(ids[1])
        state.moveTimelineSelection(.next)
        #expect(state.orderedSelectedClips.map(\.id) == [ids[2]])

        for _ in ids.dropFirst(3) {
            state.moveTimelineSelection(.next)
        }
        state.moveTimelineSelection(.next)
        #expect(state.selectedClipID == ids.last)
        #expect(scrollTargets == Array(ids.dropFirst(2)))

        state.moveTimelineSelection(.previous)
        #expect(state.selectedClipID == ids[10])
        #expect(scrollTargets.last == ids[10])
    }

    @Test func keyboardSelectionUsesTheFilteredBoardAndHandlesNoResults() async throws {
        let (store, state) = fixture(count: 12)
        defer { store.destroyEphemeralFiles() }
        let board = store.pinnedPinboard
        for text in ["Synthetic 11", "Synthetic 10", "Synthetic 2"] {
            let clip = try #require(store.clips.first { $0.plainText == text })
            store.pin(clip, to: board)
        }
        await settleNotifications()

        state.selectedTab = .pinned
        state.setQueryFromExternal("Synthetic 1")
        await state.awaitSearchResults()
        let ids = state.visibleClips.map(\.id)
        try #require(ids.count == 2)

        state.selectFirst()
        state.moveTimelineSelection(.next)
        #expect(state.selectedClipID == ids.last)

        state.setQueryFromExternal("no match")
        await state.awaitSearchResults()
        state.moveTimelineSelection(.next)
        #expect(state.selectedClipID == nil)
    }

    @Test func contentEditsRefreshSearchAndCardSummary() async throws {
        let (store, state) = fixture(count: 2)
        defer { store.destroyEphemeralFiles() }
        await settleNotifications()
        let item = try #require(store.clips.first)
        let before = ClipVisualCache.shared.cardText(for: item)
        state.setQueryFromExternal("replacement")
        await state.awaitSearchResults()
        #expect(state.visibleClips.isEmpty)
        store.update(item, plainText: "replacement café")
        await settleNotifications()
        await state.awaitSearchResults()
        #expect(state.visibleClips.map(\.id) == [item.id])
        let after = ClipVisualCache.shared.cardText(for: item)
        #expect(after.text == "replacement café")
        #expect(before != after)
        store.delete(item)
        await settleNotifications()
        await state.awaitSearchResults()
        #expect(state.visibleClips.isEmpty)
        #expect(state.selectedClipID == nil)
    }

    @Test func combinedFiltersClearFiltersSearchAllHistoryAndFlushPendingSearch() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("PasteItEphemeral-UX07-\(UUID())")
        let settings = AppSettings()
        let store = HistoryStore(ephemeralBlobRoot: root, settings: settings)
        defer { store.destroyEphemeralFiles() }

        let now = Date()
        let recentSafari = ClipItem(
            createdAt: now.addingTimeInterval(-300),
            title: "Alpha",
            plainText: "Alpha Safari note",
            primaryType: .text,
            pasteboardTypes: ["public.utf8-plain-text"],
            sourceAppName: "Safari",
            contentHash: "ux07-1"
        )
        let oldSafari = ClipItem(
            createdAt: now.addingTimeInterval(-14 * 86_400),
            title: "Alpha old",
            plainText: "Alpha Safari archive",
            primaryType: .text,
            pasteboardTypes: ["public.utf8-plain-text"],
            sourceAppName: "Safari",
            contentHash: "ux07-2"
        )
        let recentXcode = ClipItem(
            createdAt: now.addingTimeInterval(-120),
            title: "Alpha Xcode",
            plainText: "Alpha Xcode snippet",
            primaryType: .text,
            pasteboardTypes: ["public.utf8-plain-text"],
            sourceAppName: "Xcode",
            contentHash: "ux07-3"
        )
        store.context.insert(recentSafari)
        store.context.insert(oldSafari)
        store.context.insert(recentXcode)
        store.refresh()

        let state = AppState(settings: settings, historyStore: store, searchService: SearchService())
        await settleNotifications()

        state.setFilter(.text)
        state.setDateFilter(.week)
        state.setSourceApp("Safari")
        state.applySearchTyping("Alpha")
        await state.flushPendingSearchIfNeeded()
        #expect(state.visibleClips.map(\.id) == [recentSafari.id])

        // Moving to Pinned keeps query/filters and yields empty until Search All History.
        state.selectedTab = .pinned
        await state.awaitSearchResults()
        #expect(state.visibleClips.isEmpty)
        state.searchAllHistory()
        await state.awaitSearchResults()
        #expect(state.visibleClips.map(\.id) == [recentSafari.id])

        // Clearing filters preserves the text query and strips embedded filter operators.
        state.setQueryFromExternal("Alpha type:text date:week app:Safari")
        await state.flushPendingSearchIfNeeded()
        state.clearAllFilters()
        await state.awaitSearchResults()
        #expect(state.query == "Alpha")
        #expect(state.selectedFilter == .all)
        #expect(state.selectedDateFilter == .all)
        #expect(state.selectedSourceApp == nil)
        #expect(state.visibleClips.count == 3)
    }
}
