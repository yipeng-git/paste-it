import Foundation
import Testing
@testable import PasteItCore

@Suite("Direct type-to-search and UX-07 helpers")
struct DirectSearchTests {
    @Test func printableKeysTriggerDirectSearch() {
        #expect(DirectSearchKeyFilter.shouldTrigger(keyCode: 0, charactersIgnoringModifiers: "a", modifiers: []))
        #expect(DirectSearchKeyFilter.shouldTrigger(keyCode: 6, charactersIgnoringModifiers: "z", modifiers: []))
        #expect(DirectSearchKeyFilter.shouldTrigger(keyCode: 0, charactersIgnoringModifiers: "A", modifiers: [.shift]))
        #expect(DirectSearchKeyFilter.shouldTrigger(keyCode: 29, charactersIgnoringModifiers: "0", modifiers: []))
        #expect(DirectSearchKeyFilter.shouldTrigger(keyCode: 19, charactersIgnoringModifiers: "@", modifiers: [.shift]))
        #expect(DirectSearchKeyFilter.shouldTrigger(keyCode: 44, charactersIgnoringModifiers: "/", modifiers: []))
        #expect(DirectSearchKeyFilter.shouldTrigger(keyCode: 41, charactersIgnoringModifiers: ":", modifiers: [.shift]))
        #expect(DirectSearchKeyFilter.shouldTrigger(keyCode: 0, charactersIgnoringModifiers: "ф", modifiers: []))
    }

    @Test func navigationAndModifierKeysDoNotTriggerDirectSearch() {
        let excludedKeys: [(Int, String)] = [
            (49, " "),
            (36, "\r"),
            (76, "\r"),
            (53, "\u{1B}"),
            (48, "\t"),
            (51, "\u{7F}"),
            (117, "\u{F728}"),
            (123, "\u{F702}"),
            (124, "\u{F703}"),
            (125, "\u{F701}"),
            (126, "\u{F700}"),
            (115, "\u{F729}"),
            (119, "\u{F72B}"),
            (116, "\u{F72C}"),
            (121, "\u{F72D}"),
            (122, "\u{F704}"),
            (57, "")
        ]
        for (code, chars) in excludedKeys {
            #expect(
                !DirectSearchKeyFilter.shouldTrigger(keyCode: code, charactersIgnoringModifiers: chars, modifiers: [])
            )
        }

        #expect(!DirectSearchKeyFilter.shouldTrigger(keyCode: 8, charactersIgnoringModifiers: "c", modifiers: [.command]))
        #expect(!DirectSearchKeyFilter.shouldTrigger(keyCode: 3, charactersIgnoringModifiers: "f", modifiers: [.command]))
        #expect(!DirectSearchKeyFilter.shouldTrigger(keyCode: 18, charactersIgnoringModifiers: "1", modifiers: [.command]))
        #expect(!DirectSearchKeyFilter.shouldTrigger(keyCode: 45, charactersIgnoringModifiers: "n", modifiers: [.control]))
        #expect(!DirectSearchKeyFilter.shouldTrigger(keyCode: 0, charactersIgnoringModifiers: "a", modifiers: [.option]))
        #expect(!DirectSearchKeyFilter.shouldTrigger(keyCode: 9, charactersIgnoringModifiers: "v", modifiers: [.command, .shift]))
        #expect(!DirectSearchKeyFilter.shouldTrigger(keyCode: 0, charactersIgnoringModifiers: "\u{0000}", modifiers: []))
        #expect(!DirectSearchKeyFilter.shouldTrigger(keyCode: 0, charactersIgnoringModifiers: "\u{F700}", modifiers: []))
        #expect(!DirectSearchKeyFilter.shouldTrigger(keyCode: 0, charactersIgnoringModifiers: nil, modifiers: []))
        #expect(!DirectSearchKeyFilter.shouldTrigger(keyCode: 0, charactersIgnoringModifiers: "", modifiers: []))
    }

    @Test func ocrExcerptHighlightsMatchesAndCentersLongSnippets() {
        #expect(SearchExcerptBuilder.ocrExcerpt(in: "Hello world", query: "") == nil)
        #expect(SearchExcerptBuilder.ocrExcerpt(in: "Hello world", query: "type:image") == nil)
        #expect(SearchExcerptBuilder.ocrExcerpt(in: "Hello world", query: "missing") == nil)
        #expect(SearchExcerptBuilder.ocrExcerpt(in: "   \n  ", query: "hello") == nil)

        #expect(
            SearchExcerptBuilder.ocrExcerpt(in: "Invoice\n#4821\nTotal $99", query: "4821")
                == "Invoice #4821 Total $99"
        )
        #expect(
            SearchExcerptBuilder.ocrExcerpt(in: "Cafe menu item", query: "café")
                == "Cafe menu item"
        )
        #expect(
            SearchExcerptBuilder.ocrExcerpt(in: "Invoice #4821 Total", query: "invoice missing") == nil
        )

        let longOCR = String(repeating: "prefix text ", count: 8)
            + "TARGET_CODE_9921 "
            + String(repeating: "suffix text ", count: 8)
        let excerpt = SearchExcerptBuilder.ocrExcerpt(in: longOCR, query: "target_code_9921", maxLength: 60)
        #expect(excerpt != nil)
        #expect(excerpt?.hasPrefix("…") == true)
        #expect(excerpt?.hasSuffix("…") == true)
        #expect(excerpt?.localizedCaseInsensitiveContains("target_code_9921") == true)

        let cjkOCR = "系统设置 辅助功能 已开启 剪贴板历史 星河关键词 检索测试内容"
        let cjkExcerpt = SearchExcerptBuilder.ocrExcerpt(in: cjkOCR, query: "星河关键词", maxLength: 16)
        #expect(cjkExcerpt?.contains("星河关键词") == true)
    }

    @Test func dateFilterOptionsAndTokenStrippingWorkConsistently() {
        let calendar = Calendar(identifier: .gregorian)
        let now = Date(timeIntervalSince1970: 1_766_000_000)

        #expect(DateFilterOption.all.dateRange(now: now, calendar: calendar) == nil)
        #expect(DateFilterOption.today.dateRange(now: now, calendar: calendar)?.contains(now) == true)
        #expect(DateFilterOption.week.dateRange(now: now, calendar: calendar)?.contains(now.addingTimeInterval(-6 * 86_400)) == true)
        #expect(DateFilterOption.week.dateRange(now: now, calendar: calendar)?.contains(now.addingTimeInterval(-8 * 86_400)) == false)
        #expect(DateFilterOption.month.dateRange(now: now, calendar: calendar)?.contains(now.addingTimeInterval(-20 * 86_400)) == true)

        let raw = "invoice type:image date:week app:Safari 4821"
        #expect(SearchQuery.strippingTypeTokens(from: raw) == "invoice date:week app:Safari 4821")
        #expect(SearchQuery.strippingDateTokens(from: raw) == "invoice type:image app:Safari 4821")
        #expect(SearchQuery.strippingAppTokens(from: raw) == "invoice type:image date:week 4821")
    }

    @Test func emptyStateModelReflectsScopeAndRecoveryActions() {
        let scoped = SearchEmptyStateModel(
            hasQuery: true,
            isOnAllHistoryTab: false,
            tabDisplayName: "Pinned",
            selectedFilter: .image,
            selectedDateFilter: .today,
            selectedSourceApp: "Safari"
        )
        #expect(scoped.canSearchAllHistory == true)
        #expect(scoped.canClearFilters == true)
        #expect(scoped.canClearSearch == true)
        #expect(scoped.scopeSummary?.contains("Pinned") == true)
        #expect(scoped.scopeSummary?.contains("Safari") == true)

        let plainQuery = SearchEmptyStateModel(
            hasQuery: true,
            isOnAllHistoryTab: true,
            tabDisplayName: nil,
            selectedFilter: .all,
            selectedDateFilter: .all,
            selectedSourceApp: nil
        )
        #expect(plainQuery.scopeSummary == nil)
        #expect(plainQuery.canSearchAllHistory == false)
        #expect(plainQuery.canClearFilters == false)
        #expect(plainQuery.canClearSearch == true)
    }
}
