import AppKit
import SwiftUI
import PasteItCore

struct DirectPastePermissionView: View {
    var showsReadyDetail: Bool = false
    @State private var trusted = SystemPasteSynthesizer.isAccessibilityTrusted

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: trusted ? "checkmark.shield.fill" : "hand.tap.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(trusted ? Color.green : Color.orange)
                .frame(width: 30, height: 30)
                .background(
                    (trusted ? Color.green : Color.orange).opacity(0.14),
                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                )
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(
                    trusted
                        ? L10n.tr("action.permissionReady", default: "Direct paste is enabled")
                        : L10n.tr("action.permissionNeeded", default: "Direct paste needs Accessibility")
                )
                .font(.callout.weight(.medium))

                if !trusted {
                    Text(L10n.tr("action.permissionDetail", default: "Accessibility lets Paste It send ⌘V to your destination app. You can still copy clips and paste them manually without granting access."))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else if showsReadyDetail {
                    Text(L10n.tr("settings.permissionReadyDetail", default: "Accessibility is granted for one-step paste, ⌃⌘V plain paste, and Paste Stack."))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer(minLength: 8)

            if trusted {
                Text(L10n.tr("settings.statusReady", default: "Ready"))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.green)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.green.opacity(0.14), in: Capsule())
            } else {
                Button(L10n.tr("action.enablePaste", default: "Enable Direct Paste")) {
                    SystemPasteSynthesizer.openAccessibilitySettings()
                }
                .controlSize(.small)
            }
        }
        .padding(.vertical, 2)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            trusted = SystemPasteSynthesizer.isAccessibilityTrusted
        }
        .onAppear { trusted = SystemPasteSynthesizer.isAccessibilityTrusted }
    }
}
