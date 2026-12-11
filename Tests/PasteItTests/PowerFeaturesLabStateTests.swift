import PasteItCore
import Testing

struct PowerFeaturesLabStateTests {
    @Test
    func liveSpacePreviewAndInlineEditSaveCompletesFirstModule() {
        var state = PowerFeaturesLabState(initialPreviewText: "Thu 3:00 PM")
        #expect(state.currentModule == .previewAndEdit)
        #expect(!state.isPreviewBubbleOpen)

        state.syncLivePreview(isOpen: true, clipText: "Thu 3:00 PM")
        #expect(state.isPreviewBubbleOpen)
        #expect(state.visualState(for: .space, in: [.space]) == .completed)

        state.noteLiveEditStarted()
        #expect(state.isEditingInBubble)
        #expect(state.visualState(for: .e, in: [.command, .e]) == .completed)

        state.noteLiveClipEdited("Fri 4:30 PM · Online")
        #expect(state.previewClipText == "Fri 4:30 PM · Online")
        #expect(!state.isEditingInBubble)
        #expect(state.didSaveInlineEdit)
        #expect(state.completedModules.contains(.previewAndEdit))
        #expect(state.masteredCount == 1)
    }

    @Test
    func plainPasteTracksFormattedComparisonAndPlainCompletionChord() {
        var state = PowerFeaturesLabState()
        state.selectModule(.plainPaste)

        state.noteFormattedPasteObserved()
        #expect(state.didTryFormattedPaste)
        #expect(!state.completedModules.contains(.plainPaste))
        #expect(state.visualState(for: .v, in: [.command, .v]) == .completed)

        state.triggerPlainPaste(pastedText: "Q4 Launch — Ship Clean Copy", viaTimelineShiftReturn: false)
        #expect(state.didPastePlainText)
        #expect(state.lastPlainPastedText == "Q4 Launch — Ship Clean Copy")
        #expect(state.completedModules.contains(.plainPaste))
        #expect(state.visualState(for: .control, in: [.control, .command, .v]) == .completed)
        #expect(state.visualState(for: .v, in: [.shift, .returnKey]) == .idle)
    }

    @Test
    func liveMultiSelectRequiresAtLeastTwoClipsAndPreservesOrder() {
        var state = PowerFeaturesLabState()
        state.selectModule(.multiSelect)

        state.syncLiveMultiSelection(titles: ["Only One"])
        let singleAttempt = state.commitLiveMultiSelectPaste(lines: ["Only One"])
        #expect(!singleAttempt)
        #expect(state.multiSelectNeedsMoreWarning)
        #expect(!state.completedModules.contains(.multiSelect))

        state.syncLiveMultiSelection(titles: ["Alex Chen", "alex@paste-it.app"])
        #expect(!state.multiSelectNeedsMoreWarning)

        let multiAttempt = state.commitLiveMultiSelectPaste(
            lines: ["Alex Chen", "alex@paste-it.app"],
            viaShiftReturn: true
        )
        #expect(multiAttempt)
        #expect(state.multiPastedLines == ["Alex Chen", "alex@paste-it.app"])
        #expect(state.completedModules.contains(.multiSelect))
        #expect(state.visualState(for: .returnKey, in: [.shift, .returnKey]) == .completed)
    }

    @Test
    func livePasteStackSyncAndTwoFieldFillCompletesModule() {
        var state = PowerFeaturesLabState()
        state.selectModule(.pasteStack)

        state.syncLivePasteStack(isCollecting: true, isFIFO: true, itemTitles: [])
        #expect(state.isStackOpen)
        // Exact chord scoping: ⇧⌘C completion must not mark standalone ⌘C or ⌘V chords completed.
        #expect(state.visualState(for: .c, in: [.shift, .command, .c]) == .completed)
        #expect(state.visualState(for: .c, in: [.command, .c]) == .idle)
        #expect(state.visualState(for: .command, in: [.command, .v]) == .idle)

        let firstIdx = state.nextAvailableSnippetIndex(totalCount: 2)
        #expect(firstIdx == 0)
        state.noteSnippetCopied(index: 0)
        state.syncLivePasteStack(
            isCollecting: true,
            isFIFO: false,
            itemTitles: ["Alex Chen", "alex@paste-it.app"]
        )
        #expect(state.maxObservedStackDepth == 2)
        #expect(!state.isStackFIFO)
        #expect(state.nextStackItem == "alex@paste-it.app")

        // Pop 1 into field 0, Pop 2 into field 1
        state.syncLivePasteStack(isCollecting: true, isFIFO: false, itemTitles: ["Alex Chen"])
        state.updateStackFormField(index: 0, value: "alex@paste-it.app", fromStackPop: true)
        #expect(!state.completedModules.contains(.pasteStack))
        #expect(state.visualState(for: .v, in: [.command, .v]) == .completed)

        state.syncLivePasteStack(isCollecting: true, isFIFO: false, itemTitles: [])
        state.updateStackFormField(index: 1, value: "Alex Chen", fromStackPop: true)
        #expect(state.completedModules.contains(.pasteStack))
    }
}
