import AppKit
import Carbon.HIToolbox
import PasteItCore
import SwiftUI

/// Compact tactile keycap matching `InteractiveKeycapView` (`.compact` preset) 1-to-1.
struct ShortcutKeycapBadge: View {
    let symbol: String
    var state: KeycapVisualState = .idle

    private var isModifierSymbol: Bool {
        symbol == "⌘" || symbol == "⇧" || symbol == "⌃" || symbol == "⌥"
    }

    private var isPressed: Bool { state == .pressed }
    private var isCompleted: Bool { state == .completed }

    private var width: CGFloat {
        if symbol == "Space" { return 52 }
        if symbol == "↩" { return 34 }
        if symbol == "⇧" || symbol == "⌘" { return 27 }
        if symbol.count >= 4 { return 48 }
        if symbol.count == 3 { return 34 }
        if symbol.count == 2 { return 29 }
        return 25
    }

    var body: some View {
        let radius: CGFloat = 6.5
        let lip: CGFloat = 1.8

        ZStack {
            // Bottom keycap lip (collapses when pressed down).
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(lipColor)
                .offset(y: isPressed ? 0 : lip)

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(fillColor)
                .overlay {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .stroke(borderColor, lineWidth: isPressed || isCompleted ? 1.5 : 1)
                }
                .overlay {
                    Text(symbol)
                        .font(.system(size: isModifierSymbol ? 12.5 : 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(labelColor)
                        .lineLimit(1)
                }
                .offset(y: isPressed ? lip : 0)
        }
        .frame(minWidth: width, maxWidth: width, minHeight: 23, maxHeight: 23)
        .scaleEffect(isCompleted ? 1.05 : 1.0)
        .animation(.spring(response: 0.16, dampingFraction: 0.72), value: state)
    }

    private var fillColor: Color {
        switch state {
        case .idle:
            return Color(nsColor: .controlBackgroundColor)
        case .pressed:
            return Color.accentColor.opacity(0.22)
        case .completed:
            return Color.green.opacity(0.20)
        }
    }

    private var borderColor: Color {
        switch state {
        case .idle:
            return Color.primary.opacity(0.20)
        case .pressed:
            return Color.accentColor
        case .completed:
            return Color.green.opacity(0.85)
        }
    }

    private var lipColor: Color {
        switch state {
        case .idle:
            return Color.primary.opacity(0.16)
        case .pressed:
            return Color.clear
        case .completed:
            return Color.green.opacity(0.35)
        }
    }

    private var labelColor: Color {
        switch state {
        case .idle:
            return .primary
        case .pressed:
            return Color.accentColor
        case .completed:
            return .green
        }
    }
}

/// Renders a `HotKeyBinding` as tactile keycaps ordered per Apple HIG (`⌃⌥⇧⌘` + key),
/// optionally responding live to keyboard and mouse presses via `SettingsKeycapMonitor`.
struct ShortcutKeyChordDisplay: View {
    let binding: HotKeyBinding
    var liveHighlight: Bool = false
    var bottomPadding: CGFloat = 2

    @ObservedObject private var monitor = SettingsKeycapMonitor.shared
    @State private var isMousePressed = false

    private var parts: [ShortcutKeyPart] {
        binding.liveKeyParts
    }

    private var accessibilityText: String {
        parts.map(\.symbol).joined()
    }

    var body: some View {
        let content = HStack(spacing: 4) {
            ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                ShortcutKeycapBadge(
                    symbol: part.symbol,
                    state: liveHighlight
                        ? monitor.visualState(for: part, binding: binding, isMousePressed: isMousePressed)
                        : .idle
                )
            }
        }
        .padding(.bottom, bottomPadding)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)

        if liveHighlight {
            content
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in
                            if !isMousePressed { isMousePressed = true }
                        }
                        .onEnded { _ in
                            isMousePressed = false
                        }
                )
        } else {
            content
        }
    }
}

/// Renders a built-in (non-editable) shortcut chord with live keyboard and mouse press feedback.
struct LiveStaticKeyChordView: View {
    let parts: [ShortcutKeyPart]
    let binding: HotKeyBinding?
    var isDigitRangeChord: Bool = false
    let accessibilitySummary: String

    @ObservedObject private var monitor = SettingsKeycapMonitor.shared
    @State private var isMousePressed = false

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                ShortcutKeycapBadge(
                    symbol: part.symbol,
                    state: monitor.visualState(
                        for: part,
                        binding: binding,
                        isDigitRangeChord: isDigitRangeChord,
                        isMousePressed: isMousePressed
                    )
                )
            }
        }
        .padding(.bottom, 2)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isMousePressed { isMousePressed = true }
                }
                .onEnded { _ in
                    isMousePressed = false
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }
}

/// Manages a local key-event monitor while a single shortcut recorder row is active.
@MainActor
final class ShortcutCaptureSession: ObservableObject {
    @Published private(set) var liveModifiers: HotKeyModifiers = []

    private var keyMonitor: Any?
    private var windowObserver: NSObjectProtocol?
    private var appObserver: NSObjectProtocol?
    private var onCommit: ((HotKeyBinding) -> Void)?
    private var onCancel: (() -> Void)?

    func begin(
        onCommit: @escaping (HotKeyBinding) -> Void,
        onCancel: @escaping () -> Void
    ) {
        stop()
        self.onCommit = onCommit
        self.onCancel = onCancel
        liveModifiers = HotKeyModifiers(eventModifierFlags: NSEvent.modifierFlags)

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged]) { [weak self] event in
            guard let self else { return event }
            return self.handle(event)
        }

        windowObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.didResignKeyNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.cancel()
            }
        }

        appObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didResignActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.cancel()
            }
        }
    }

    func stop() {
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
            self.keyMonitor = nil
        }
        if let windowObserver {
            NotificationCenter.default.removeObserver(windowObserver)
            self.windowObserver = nil
        }
        if let appObserver {
            NotificationCenter.default.removeObserver(appObserver)
            self.appObserver = nil
        }
        liveModifiers = []
        onCommit = nil
        onCancel = nil
    }

    private func cancel() {
        let handler = onCancel
        stop()
        handler?()
    }

    private func handle(_ event: NSEvent) -> NSEvent? {
        switch event.type {
        case .flagsChanged:
            liveModifiers = HotKeyModifiers(eventModifierFlags: event.modifierFlags)
            return nil

        case .keyDown:
            if event.isARepeat {
                return nil
            }
            let modifiers = HotKeyModifiers(eventModifierFlags: event.modifierFlags)
            if Int(event.keyCode) == kVK_Escape && modifiers.isEmpty {
                cancel()
                return nil
            }
            let candidate = HotKeyBinding(keyCode: event.keyCode, modifiers: modifiers)
            let handler = onCommit
            stop()
            handler?(candidate)
            return nil

        default:
            return event
        }
    }
}

/// Settings row showing bare live-animated keycaps alongside a trailing native Edit button.
struct ShortcutRecorderRow: View {
    let title: String
    let binding: HotKeyBinding
    let isDefault: Bool
    let isRecording: Bool
    let errorMessage: String?
    let onStartRecording: () -> Void
    let onCancelRecording: () -> Void
    let onRecord: (HotKeyBinding) -> Void
    let onReset: () -> Void

    @StateObject private var captureSession = ShortcutCaptureSession()

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            LabeledContent {
                if isRecording {
                    HStack(spacing: 8) {
                        recordingPill

                        Button(L10n.tr("common.cancel", default: "Cancel")) {
                            captureSession.stop()
                            onCancelRecording()
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .help(L10n.tr("settings.shortcut.escToCancel", default: "Press Esc to cancel"))
                    }
                } else {
                    HStack(spacing: 8) {
                        ShortcutKeyChordDisplay(binding: binding, liveHighlight: true)

                        if !isDefault {
                            Button(action: onReset) {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(.secondary)
                                    .frame(width: 22, height: 22)
                            }
                            .buttonStyle(.borderless)
                            .help(L10n.tr("settings.shortcut.resetOne", default: "Restore default shortcut"))
                            .accessibilityLabel(L10n.tr("settings.shortcut.resetOne", default: "Restore default shortcut"))
                        }

                        Button(L10n.tr("settings.shortcut.edit", default: "Edit")) {
                            onStartRecording()
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .help(L10n.tr("settings.shortcut.clickToRecord", default: "Click to change shortcut"))
                    }
                }
            } label: {
                Text(title)
            }

            if let errorMessage, !errorMessage.isEmpty {
                Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onChange(of: isRecording) { _, active in
            if active {
                captureSession.begin(onCommit: onRecord, onCancel: onCancelRecording)
            } else {
                captureSession.stop()
            }
        }
        .onDisappear {
            if isRecording {
                captureSession.stop()
                onCancelRecording()
            }
        }
    }

    private var recordingPill: some View {
        HStack(spacing: 5) {
            if captureSession.liveModifiers.isEmpty {
                Text(L10n.tr("settings.shortcut.pressKeys", default: "Press shortcut…"))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.accentColor)
            } else {
                ForEach(Array(captureSession.liveModifiers.displaySymbols.enumerated()), id: \.offset) { _, symbol in
                    ShortcutKeycapBadge(symbol: symbol, state: .pressed)
                }
                Text("…")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
            }
            Spacer(minLength: 4)
            Text("Esc")
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 5)
                .padding(.vertical, 2)
                .background {
                    Capsule(style: .continuous)
                        .fill(Color.primary.opacity(0.07))
                }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 3)
        .frame(minWidth: 132, minHeight: 28)
        .background {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.accentColor.opacity(0.12))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.accentColor, lineWidth: 1.5)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 9.5, style: .continuous)
                .stroke(Color.accentColor.opacity(0.22), lineWidth: 2)
                .padding(-1.5)
        }
        .shadow(color: Color.accentColor.opacity(0.22), radius: 3, x: 0, y: 0)
    }
}
