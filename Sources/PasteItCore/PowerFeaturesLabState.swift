import Foundation

/// Interactive modules in the live-panel Power Features Lab (`Settings → About → Help`).
public enum PowerFeatureModule: Int, CaseIterable, Identifiable, Sendable {
    case previewAndEdit = 0
    case plainPaste = 1
    case multiSelect = 2
    case pasteStack = 3

    public var id: Int { rawValue }

    public var analyticsStepName: String {
        switch self {
        case .previewAndEdit: return "browse"
        case .plainPaste: return "plain_paste"
        case .multiSelect: return "organize"
        case .pasteStack: return "stack"
        }
    }
}

/// Pure, isolated state machine for the 4-module live-panel Power Features Lab.
/// Receives real panel telemetry from `PowerFeaturesLabController` while keeping
/// transition rules and chord highlights deterministic and unit-testable.
public struct PowerFeaturesLabState: Equatable, Sendable {
    public private(set) var currentModule: PowerFeatureModule = .previewAndEdit
    public private(set) var completedModules: Set<PowerFeatureModule> = []
    public private(set) var pressedKeys: Set<InteractiveKeyToken> = []
    public private(set) var completedChord: [InteractiveKeyToken] = []

    // Module 0: Real Space Preview Bubble & ⌘E Inline Edit
    public private(set) var isPreviewBubbleOpen = false
    public private(set) var isEditingInBubble = false
    public private(set) var previewClipText: String
    public private(set) var didSaveInlineEdit = false

    // Module 1: Real Rich Clipboard → One-Shot Plain Paste (⌃⌘V / ⇧↩)
    public private(set) var didTryFormattedPaste = false
    public private(set) var didPastePlainText = false
    public private(set) var lastPlainPastedText: String = ""

    // Module 2: Real Timeline ⌘-Click Multi-Select Sequential Paste
    public private(set) var liveSelectedTitles: [String] = []
    public private(set) var multiPastedLines: [String] = []
    public private(set) var multiSelectNeedsMoreWarning = false

    // Module 3: Real Right-Edge Paste Stack Queue (⇧⌘C → ⌘C → ⌘V)
    public private(set) var isStackOpen = false
    public private(set) var isStackFIFO = true
    public private(set) var stackQueue: [String] = []
    public private(set) var maxObservedStackDepth: Int = 0
    public private(set) var copiedSnippetIndices: Set<Int> = []
    public private(set) var stackFormFields: [String] = ["", ""]

    private let defaultPreviewText: String

    public init(initialPreviewText: String = "Design sync — Thu 3:00 PM · Room B") {
        self.defaultPreviewText = initialPreviewText
        self.previewClipText = initialPreviewText
    }

    public var masteredCount: Int {
        completedModules.count
    }

    public var isAllMastered: Bool {
        completedModules.count == PowerFeatureModule.allCases.count
    }

    public var isCurrentModuleCompleted: Bool {
        completedModules.contains(currentModule)
    }

    public var nextStackItem: String? {
        isStackFIFO ? stackQueue.first : stackQueue.last
    }

    public func visualState(
        for token: InteractiveKeyToken,
        in chord: [InteractiveKeyToken]? = nil
    ) -> KeycapVisualState {
        if let chord {
            if !completedChord.isEmpty && completedChord == chord {
                return .completed
            }
        } else if completedChord.contains(token) {
            return .completed
        }
        if pressedKeys.contains(token) {
            return .pressed
        }
        return .idle
    }

    // MARK: - Navigation & Reset

    public mutating func selectModule(_ module: PowerFeatureModule) {
        currentModule = module
        completedChord.removeAll()
        pressedKeys.removeAll()
        multiSelectNeedsMoreWarning = false
    }

    public mutating func advanceToNextModule() {
        let all = PowerFeatureModule.allCases
        if let idx = all.firstIndex(of: currentModule), idx + 1 < all.count {
            selectModule(all[idx + 1])
        }
    }

    public mutating func resetAll(previewText: String? = nil) {
        let seed = previewText ?? defaultPreviewText
        self = PowerFeaturesLabState(initialPreviewText: seed)
    }

    // MARK: - Live Keypress Tracking

    public mutating func updateModifiers(
        command: Bool,
        shift: Bool,
        control: Bool,
        option: Bool
    ) {
        setKey(.command, active: command)
        setKey(.shift, active: shift)
        setKey(.control, active: control)
        setKey(.option, active: option)
    }

    public mutating func keyDown(_ token: InteractiveKeyToken) {
        pressedKeys.insert(token)
    }

    public mutating func keyUp(_ token: InteractiveKeyToken) {
        pressedKeys.remove(token)
    }

    public mutating func clearPressedKeys() {
        pressedKeys.removeAll()
    }

    public mutating func clearCompletedChord() {
        completedChord.removeAll()
    }

    public mutating func noteChordTriggered(_ chord: [InteractiveKeyToken]) {
        completedChord = chord
    }

    private mutating func setKey(_ token: InteractiveKeyToken, active: Bool) {
        if active {
            pressedKeys.insert(token)
        } else {
            pressedKeys.remove(token)
        }
    }

    // MARK: - Module 0: Real Space Preview & ⌘E Inline Edit

    public mutating func syncLivePreview(isOpen: Bool, clipText: String? = nil) {
        let openedNow = !isPreviewBubbleOpen && isOpen
        isPreviewBubbleOpen = isOpen
        if !isOpen {
            isEditingInBubble = false
        }
        if let clipText {
            let trimmed = clipText.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                previewClipText = trimmed
            }
        }
        if openedNow && currentModule == .previewAndEdit {
            completedChord = [.space]
        }
    }

    public mutating func noteLiveEditStarted() {
        isPreviewBubbleOpen = true
        isEditingInBubble = true
        if currentModule == .previewAndEdit {
            completedChord = [.command, .e]
        }
    }

    public mutating func noteLiveClipEdited(_ updatedText: String) {
        let trimmed = updatedText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        previewClipText = trimmed
        isEditingInBubble = false
        didSaveInlineEdit = true
        completedModules.insert(.previewAndEdit)
        if currentModule == .previewAndEdit {
            completedChord = [.command, .e]
        }
    }

    // MARK: - Module 1: One-Shot Plain Paste

    public mutating func noteFormattedPasteObserved() {
        didTryFormattedPaste = true
        if currentModule == .plainPaste {
            completedChord = [.command, .v]
        }
    }

    public mutating func triggerPlainPaste(
        pastedText: String = "",
        viaTimelineShiftReturn: Bool = false
    ) {
        didPastePlainText = true
        if !pastedText.isEmpty {
            lastPlainPastedText = pastedText
        }
        completedModules.insert(.plainPaste)
        completedChord = viaTimelineShiftReturn ? [.shift, .returnKey] : [.control, .command, .v]
    }

    // MARK: - Module 2: Real Timeline ⌘-Click Multi-Select Sequential Paste

    public mutating func syncLiveMultiSelection(titles: [String]) {
        liveSelectedTitles = titles
        if titles.count >= 2 {
            multiSelectNeedsMoreWarning = false
        }
    }

    @discardableResult
    public mutating func commitLiveMultiSelectPaste(
        lines: [String],
        viaShiftReturn: Bool = false
    ) -> Bool {
        let cleaned = lines
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard cleaned.count >= 2 else {
            multiSelectNeedsMoreWarning = true
            return false
        }
        multiPastedLines = cleaned
        multiSelectNeedsMoreWarning = false
        completedModules.insert(.multiSelect)
        completedChord = viaShiftReturn ? [.shift, .returnKey] : [.returnKey]
        return true
    }

    // MARK: - Module 3: Real Right-Edge Paste Stack Queue

    public mutating func syncLivePasteStack(
        isCollecting: Bool,
        isFIFO: Bool,
        itemTitles: [String]
    ) {
        let wasOpen = isStackOpen
        let previousCount = stackQueue.count
        let nowOpen = isCollecting || !itemTitles.isEmpty

        isStackOpen = nowOpen
        isStackFIFO = isFIFO
        stackQueue = itemTitles
        maxObservedStackDepth = max(maxObservedStackDepth, itemTitles.count)

        if currentModule == .pasteStack {
            if !wasOpen && nowOpen {
                completedChord = [.shift, .command, .c]
            } else if itemTitles.count > previousCount {
                completedChord = [.command, .c]
            }
        }
    }

    public mutating func noteSnippetCopied(index: Int) {
        copiedSnippetIndices.insert(index)
        if currentModule == .pasteStack {
            completedChord = [.command, .c]
        }
    }

    /// Picks the next uncopied sample snippet index when the user presses `⌘C` in Module 3.
    public mutating func nextAvailableSnippetIndex(totalCount: Int) -> Int? {
        for idx in 0..<totalCount where !copiedSnippetIndices.contains(idx) {
            return idx
        }
        return nil
    }

    public mutating func updateStackFormField(
        index: Int,
        value: String,
        fromStackPop: Bool
    ) {
        guard stackFormFields.indices.contains(index) else { return }
        stackFormFields[index] = value

        if fromStackPop && currentModule == .pasteStack {
            completedChord = [.command, .v]
        }

        let filledCount = stackFormFields.filter {
            !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }.count
        if filledCount >= stackFormFields.count && (maxObservedStackDepth >= 1 || fromStackPop) {
            completedModules.insert(.pasteStack)
        }
    }

    public mutating func clearStackFormFields() {
        stackFormFields = Array(repeating: "", count: stackFormFields.count)
        copiedSnippetIndices.removeAll()
    }
}
