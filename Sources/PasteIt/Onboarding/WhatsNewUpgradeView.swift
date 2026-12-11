import AppKit
import PasteItCore
import SwiftUI

/// Non-intrusive upgrade welcome card (`flow == .update`, `currentWhatsNewContentVersion == 4`).
/// Never mutates the existing user's clipboard on open; invites them to try the 4 live-panel
/// workflows in Power Features Lab (or optionally replay the 30-second basic hands-on guide).
struct WhatsNewUpgradeView: View {
    static let windowWidth: CGFloat = 600
    static let windowHeight: CGFloat = 392

    let settings: AppSettings
    let analytics: OnboardingAnalyticsHandle
    let onOpenLab: (PowerFeatureModule) -> Void
    let onReplayBasics: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            headerSection
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 14)

            featureGrid
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            footerBar
                .padding(.horizontal, 22)
                .padding(.top, 12)
                .padding(.bottom, 16)
        }
        .frame(width: Self.windowWidth, height: Self.windowHeight)
        .background(Color(nsColor: .windowBackgroundColor))
        .onAppear {
            analytics.markStarted()
            analytics.markStep("whats_new_v4")
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 8) {
            HStack(spacing: 5) {
                Image(systemName: "sparkles")
                    .font(.system(size: 10.5, weight: .bold))
                Text(L10n.tr("whatsNew.v4.badge", default: "Interactive Experience Update"))
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(.indigo)
            .padding(.horizontal, 10)
            .padding(.vertical, 3.5)
            .background(Color.indigo.opacity(0.12), in: Capsule())

            Text(L10n.tr("whatsNew.v4.title", default: "Master Paste It Right Inside Live Panels"))
                .font(.system(size: 17.5, weight: .semibold))
                .multilineTextAlignment(.center)
                .lineLimit(1)

            Text(
                L10n.tr(
                    "whatsNew.v4.subtitle",
                    default: "Your clipboard history and settings are untouched. Spend 1 minute trying 4 power workflows hands-on — click any skill to jump right in:"
                )
            )
            .font(.system(size: 12))
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - 2×2 Interactive Skill Grid

    private var featureGrid: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                skillCard(
                    module: .previewAndEdit,
                    title: L10n.tr("whatsNew.v4.card1Title", default: "Space Preview & Inline Edit"),
                    subtitle: L10n.tr("whatsNew.v4.card1Subtitle", default: "Peek full content above the timeline and press ⌘E to edit text in place.")
                ) {
                    HStack(spacing: 4) {
                        miniKeycap(.space, minWidth: 46)
                        miniKeycap(.command)
                        miniKeycap(.e)
                    }
                }

                skillCard(
                    module: .plainPaste,
                    title: L10n.tr("whatsNew.v4.card2Title", default: "One-Shot Plain Paste"),
                    subtitle: L10n.tr("whatsNew.v4.card2Subtitle", default: "Strip loud web fonts and colors once while keeping your rich clipboard intact.")
                ) {
                    HStack(spacing: 3.5) {
                        miniKeycap(.control)
                        miniKeycap(.command)
                        miniKeycap(.v)
                    }
                }
            }

            HStack(spacing: 10) {
                skillCard(
                    module: .multiSelect,
                    title: L10n.tr("whatsNew.v4.card3Title", default: "⌘-Click Sequential Paste"),
                    subtitle: L10n.tr("whatsNew.v4.card3Subtitle", default: "Select multiple timeline cards and press Return to paste them all in order.")
                ) {
                    HStack(spacing: 4) {
                        miniKeycap(.command)
                        miniKeycap(.returnKey, minWidth: 32)
                    }
                }

                skillCard(
                    module: .pasteStack,
                    title: L10n.tr("whatsNew.v4.card4Title", default: "Paste Stack Queue"),
                    subtitle: L10n.tr("whatsNew.v4.card4Subtitle", default: "Collect multiple fields into the side rail, then press ⌘V repeatedly to fill forms.")
                ) {
                    HStack(spacing: 3.5) {
                        miniKeycap(.shift)
                        miniKeycap(.command)
                        miniKeycap(.c)
                    }
                }
            }
        }
    }

    private func skillCard<Chords: View>(
        module: PowerFeatureModule,
        title: String,
        subtitle: String,
        @ViewBuilder chords: () -> Chords
    ) -> some View {
        Button {
            completeAndOpenLab(module)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    chords()
                    Spacer(minLength: 4)
                    Image(systemName: "arrow.up.right.circle.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.accentColor.opacity(0.75))
                }

                VStack(alignment: .leading, spacing: 2.5) {
                    Text(title)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(nsColor: .controlBackgroundColor))
            )
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.primary.opacity(0.09), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func miniKeycap(_ token: InteractiveKeyToken, minWidth: CGFloat = 24) -> some View {
        InteractiveKeycapView(
            token: token,
            state: .idle,
            minWidth: minWidth,
            height: 22,
            size: .compact
        )
    }

    // MARK: - Footer

    private var footerBar: some View {
        HStack(spacing: 10) {
            Button(L10n.tr("whatsNew.v4.replayBasics", default: "Replay 30s Basics")) {
                stampSeen()
                analytics.markFinished(
                    outcome: "completed",
                    metadata: ["flow": "whats_new_v4", "next": "basics"]
                )
                onReplayBasics()
            }
            .buttonStyle(.borderless)
            .font(.system(size: 12))
            .foregroundStyle(.secondary)

            Spacer()

            Button(L10n.tr("whatsNew.v4.later", default: "Later")) {
                stampSeen()
                analytics.markFinished(
                    outcome: "skipped",
                    metadata: ["flow": "whats_new_v4"]
                )
                onDismiss()
            }
            .buttonStyle(.bordered)

            Button(L10n.tr("whatsNew.v4.tryLabButton", default: "Try Power Features Lab →")) {
                completeAndOpenLab(.previewAndEdit)
            }
            .keyboardShortcut(.defaultAction)
            .buttonStyle(.borderedProminent)
        }
        .frame(height: 28)
    }

    private func completeAndOpenLab(_ module: PowerFeatureModule) {
        stampSeen()
        analytics.markFinished(
            outcome: "completed",
            metadata: ["flow": "whats_new_v4", "next": "power_lab", "module": module.rawValue]
        )
        onOpenLab(module)
    }

    private func stampSeen() {
        settings.seenWhatsNewContentVersion = AppSettings.currentWhatsNewContentVersion
    }
}
