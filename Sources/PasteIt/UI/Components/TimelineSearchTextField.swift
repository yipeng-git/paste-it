import AppKit
import SwiftUI

final class SearchInputTextField: NSTextField {
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        configure()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    private func configure() {
        isBordered = false
        isBezeled = false
        drawsBackground = false
        focusRingType = .none
        isEditable = true
        isSelectable = true
        usesSingleLineMode = true
        font = .systemFont(ofSize: 13)
        textColor = .labelColor
        lineBreakMode = .byTruncatingHead
        cell?.wraps = false
        cell?.isScrollable = true
        cell?.sendsActionOnEndEditing = false
    }
}

/// Always-mounted AppKit `NSTextField` backing the timeline search pill so direct
/// type-to-search can synchronously promote focus and pass the original `NSEvent`
/// into `NSTextInputContext` (preserving ASCII and CJK IME composition).
struct TimelineSearchTextField: NSViewRepresentable {
    let placeholder: String
    let text: String
    let syncSeed: Int
    var onRegister: (NSTextField?) -> Void
    var onEditingBegan: () -> Void
    var onTextChanged: (_ text: String, _ hasMarkedText: Bool) -> Void
    var onCommitReturn: () -> Void
    var onCancelEscape: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeNSView(context: Context) -> SearchInputTextField {
        let field = SearchInputTextField()
        field.delegate = context.coordinator
        field.placeholderString = placeholder
        field.stringValue = text
        context.coordinator.lastAppliedSeed = syncSeed
        onRegister(field)
        return field
    }

    func updateNSView(_ nsView: SearchInputTextField, context: Context) {
        context.coordinator.parent = self
        if nsView.placeholderString != placeholder {
            nsView.placeholderString = placeholder
        }
        onRegister(nsView)
        if context.coordinator.lastAppliedSeed != syncSeed {
            context.coordinator.lastAppliedSeed = syncSeed
            let hasMarked = (nsView.currentEditor() as? NSTextView)?.hasMarkedText() ?? false
            if !hasMarked || nsView.stringValue != text {
                nsView.stringValue = text
            }
        }
    }

    static func dismantleNSView(_ nsView: SearchInputTextField, coordinator: Coordinator) {
        coordinator.parent.onRegister(nil)
    }

    @MainActor
    final class Coordinator: NSObject, NSTextFieldDelegate {
        var parent: TimelineSearchTextField
        var lastAppliedSeed: Int = 0

        init(parent: TimelineSearchTextField) {
            self.parent = parent
        }

        func controlTextDidBeginEditing(_ obj: Notification) {
            parent.onEditingBegan()
        }

        func controlTextDidChange(_ obj: Notification) {
            guard let textField = obj.object as? NSTextField else { return }
            let hasMarkedText = (textField.currentEditor() as? NSTextView)?.hasMarkedText() ?? false
            parent.onTextChanged(textField.stringValue, hasMarkedText)
        }

        func controlTextDidEndEditing(_ obj: Notification) {
            guard let textField = obj.object as? NSTextField else { return }
            parent.onTextChanged(textField.stringValue, false)
        }

        func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
            if textView.hasMarkedText() {
                return false
            }
            if commandSelector == #selector(NSResponder.insertNewline(_:)) {
                parent.onCommitReturn()
                return true
            }
            if commandSelector == #selector(NSResponder.cancelOperation(_:)) {
                parent.onCancelEscape()
                return true
            }
            return false
        }
    }
}
