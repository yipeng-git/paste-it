import AppKit
import Carbon
import PasteItCore
import SwiftUI

/// Fixed-geometry Coach HUD (`580 × 286`) driving Paste It's real bottom Timeline,
/// real Space Quick Preview bubble, and real right-edge Paste Stack panel.
/// Every header bar, keycap strip, action button, and practice input occupies a
/// locked frame so pressing keys, pasting text, or completing steps causes zero layout shift.
struct PowerFeaturesLabView: View {
    static let windowWidth: CGFloat = 580
    static let windowHeight: CGFloat = 286

    @ObservedObject var controller: PowerFeaturesLabController

    private var state: PowerFeaturesLabState { controller.state }

    var body: some View {
        VStack(spacing: 0) {
            topSkillBar
                .frame(height: 68)

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                liveStageCard
                    .frame(height: 158)

                footerBar
                    .frame(height: 26)
            }
            .padding(.horizontal, 16)
            .padding(.top, 11)
            .padding(.bottom, 12)
        }
        .frame(width: Self.windowWidth, height: Self.windowHeight)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    // MARK: - Top Skill Switcher Bar (Fixed 68pt Height)

    private var topSkillBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles.rectangle.stack.fill")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(.indigo)
                    Text(L10n.tr("lab.windowTitle", default: "Power Features Lab"))
                        .font(.system(size: 13, weight: .semibold))
                        .lineLimit(1)
                }
                .fixedSize(horizontal: true, vertical: false)

                Text("·")
                    .foregroundStyle(.tertiary)

                Text(livePanelSpatialBadge)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Spacer(minLength: 4)

                // Keep Reset permanently mounted so appearing/disappearing never shifts the badge.
                Button(L10n.tr("lab.reset", default: "Reset")) {
                    controller.resetAll()
                }
                .buttonStyle(.borderless)
                .font(.caption)
                .foregroundStyle(.secondary)
                .opacity(state.masteredCount > 0 ? 1 : 0)
                .disabled(state.masteredCount == 0)
                .allowsHitTesting(state.masteredCount > 0)

                Text(
                    state.isAllMastered
                        ? L10n.tr("lab.allMasteredBadge", default: "All 4 Mastered ✓")
                        : L10n.tr("lab.masteredCountBadge", default: "%lld / 4 Mastered", state.masteredCount)
                )
                .font(.system(size: 11, weight: .semibold).monospacedDigit())
                .foregroundStyle(state.isAllMastered ? Color.green : Color.secondary)
                .lineLimit(1)
                .padding(.horizontal, 8)
                .padding(.vertical, 2.5)
                .background(
                    (state.isAllMastered ? Color.green.opacity(0.14) : Color.primary.opacity(0.06)),
                    in: Capsule()
                )
                .fixedSize(horizontal: true, vertical: false)
            }
            .frame(height: 20)

            HStack(spacing: 6) {
                ForEach(PowerFeatureModule.allCases) { module in
                    skillTabButton(module)
                }
            }
            .frame(height: 28)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.45))
    }

    private var livePanelSpatialBadge: String {
        switch state.currentModule {
        case .previewAndEdit, .multiSelect:
            return L10n.tr("lab.spatial.belowTimeline", default: "↓ Operate in the real Timeline below")
        case .plainPaste:
            return L10n.tr("lab.spatial.hereAndBelow", default: "Practice box below + real Timeline")
        case .pasteStack:
            return L10n.tr("lab.spatial.rightStack", default: "→ Real Paste Stack opens on the right")
        }
    }

    private func skillTabButton(_ module: PowerFeatureModule) -> some View {
        let isActive = state.currentModule == module
        let isDone = state.completedModules.contains(module)

        return Button {
            controller.selectModule(module)
        } label: {
            HStack(spacing: 5) {
                Text("\(module.rawValue + 1).")
                    .font(.system(size: 11, weight: .bold).monospacedDigit())
                    .foregroundStyle(isActive ? Color.accentColor : .secondary)

                Text(tabTitle(for: module))
                    .font(.system(size: 11.5, weight: isActive ? .semibold : .medium))
                    .foregroundStyle(isActive ? .primary : .secondary)
                    .lineLimit(1)

                Spacer(minLength: 2)

                // Permanent 12pt checkmark slot prevents tab label shift on completion.
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(.green)
                    .frame(width: 12, height: 12)
                    .opacity(isDone ? 1 : 0)
            }
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isActive ? Color(nsColor: .controlBackgroundColor) : Color.primary.opacity(0.04))
            )
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(
                        isActive ? Color.accentColor : Color.primary.opacity(0.10),
                        lineWidth: isActive ? 1.3 : 0.85
                    )
            }
            .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func tabTitle(for module: PowerFeatureModule) -> String {
        switch module {
        case .previewAndEdit:
            return L10n.tr("lab.tab.previewEdit", default: "Space & Edit")
        case .plainPaste:
            return L10n.tr("lab.tab.plainPaste", default: "Plain Paste")
        case .multiSelect:
            return L10n.tr("lab.tab.multiSelect", default: "Multi-Select")
        case .pasteStack:
            return L10n.tr("lab.tab.pasteStack", default: "Paste Stack")
        }
    }

    // MARK: - Live Stage Card (Fixed 158pt Height)

    private var liveStageCard: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(nsColor: .controlBackgroundColor).opacity(0.55))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(
                            state.isCurrentModuleCompleted ? Color.green.opacity(0.45) : Color.primary.opacity(0.09),
                            lineWidth: state.isCurrentModuleCompleted ? 1.2 : 1
                        )
                }

            if controller.isCapturePaused {
                capturePausedOverlay
                    .padding(14)
            } else {
                Group {
                    switch state.currentModule {
                    case .previewAndEdit:
                        previewAndEditLiveCoach
                    case .plainPaste:
                        plainPasteLiveCoach
                    case .multiSelect:
                        multiSelectLiveCoach
                    case .pasteStack:
                        pasteStackLiveCoach
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
    }

    private var capturePausedOverlay: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: 15))
                    .foregroundStyle(.orange)
                Text(L10n.tr("lab.capturePausedNotice", default: "Clipboard capture is paused — resume it so sample copies appear in the real panels."))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(L10n.tr("menu.resumeCapture", default: "Resume Capture")) {
                controller.resumeCaptureFromBanner()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }

    // MARK: - Module 0: Space Preview & ⌘E Edit (Locked 3-Row Geometry)

    private var previewAndEditLiveCoach: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Row 1 (20pt): Title + Status
            HStack(spacing: 8) {
                Text(L10n.tr("lab.m0.title", default: "Preview with Space & Edit Before Pasting"))
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
                Spacer(minLength: 8)
                moduleStatusPill(
                    completed: state.didSaveInlineEdit,
                    activeText: state.isPreviewBubbleOpen
                        ? L10n.tr("lab.m0.step2Hint", default: "Step 2: Press ⌘E or click text to edit")
                        : L10n.tr("lab.m0.step1Hint", default: "Step 1: Press Space to preview")
                )
            }
            .frame(height: 20)

            // Row 2 (28pt): Locked Keycap Steps + Fixed-Slot Right Button
            HStack(spacing: 10) {
                HStack(spacing: 6) {
                    stepCheckBadge(done: state.isPreviewBubbleOpen || state.didSaveInlineEdit, number: 1)
                    labKeycap(.space, minWidth: 52, in: [.space])
                    Text(L10n.tr("lab.m0.liveSpaceLabel", default: "Open bubble"))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .fixedSize(horizontal: true, vertical: false)

                Image(systemName: "arrow.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.tertiary)

                HStack(spacing: 6) {
                    stepCheckBadge(done: state.didSaveInlineEdit, number: 2)
                    labChord([.command, .e])
                    Text(L10n.tr("lab.m0.liveEditLabel", default: "Edit text & press Esc"))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .fixedSize(horizontal: true, vertical: false)

                Spacer(minLength: 4)

                Button {
                    if state.isPreviewBubbleOpen {
                        controller.triggerRealInlineEdit()
                    } else {
                        controller.focusRealTimelineForPreview()
                    }
                } label: {
                    Text(
                        state.isPreviewBubbleOpen
                            ? L10n.tr("lab.m0.editButton", default: "Edit (⌘E)")
                            : L10n.tr("lab.m0.focusTimeline", default: "Timeline ↓")
                    )
                    .font(.system(size: 11, weight: .medium))
                    .frame(minWidth: 74)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .fixedSize(horizontal: true, vertical: false)
            }
            .frame(height: 28)

            // Row 3 (36pt): Live Readout Bar
            HStack(spacing: 8) {
                Image(
                    systemName: state.didSaveInlineEdit
                        ? "checkmark.seal.fill"
                        : (state.isPreviewBubbleOpen ? "bubble.middle.bottom.fill" : "arrow.down.circle.fill")
                )
                .font(.system(size: 12.5))
                .foregroundStyle(state.didSaveInlineEdit ? Color.green : Color.accentColor)
                .frame(width: 15)

                Text(
                    state.didSaveInlineEdit
                        ? L10n.tr("lab.m0.liveSavedPrefix", default: "Saved to real Timeline card:")
                        : L10n.tr("lab.m0.liveCurrentPrefix", default: "Selected Timeline card:")
                )
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)

                Text(state.previewClipText)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(state.didSaveInlineEdit ? Color.primary : Color.primary.opacity(0.85))
                    .lineLimit(1)
                    .truncationMode(.tail)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .frame(height: 36)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        state.didSaveInlineEdit
                            ? Color.green.opacity(0.10)
                            : Color(nsColor: .textBackgroundColor).opacity(0.75)
                    )
            )
        }
    }

    // MARK: - Module 1: Option 1 (⌃⌘V in editor) & Option 2 (⇧↩ on Timeline card) (Locked 134pt Geometry)

    private var plainPasteLiveCoach: some View {
        let hasText = controller.richPracticeAttributedText.length > 0

        return VStack(alignment: .leading, spacing: 5) {
            // Line 1 (26pt): Option 1 — In editor: ⌘V styled vs ⌃⌘V plain + Status Pill
            HStack(spacing: 6) {
                HStack(spacing: 5) {
                    optionPillBadge(L10n.tr("lab.m1.option1Badge", default: "Option 1"))
                    Text(L10n.tr("lab.m1.option1Context", default: "In editor:"))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    labChord([.command, .v])
                    Text(L10n.tr("lab.m1.vsPlain", default: "styled vs"))
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    labChord([.control, .command, .v])
                    Text(L10n.tr("lab.m1.plainTag", default: "plain"))
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                }
                .fixedSize(horizontal: true, vertical: false)

                Spacer(minLength: 4)

                moduleStatusPill(
                    completed: state.didPastePlainText,
                    activeText: state.didTryFormattedPaste
                        ? L10n.tr("lab.m1.nowTryPlainHint", default: "Styled! Now try plain")
                        : L10n.tr("lab.m1.stepHint", default: "Try Option 1 or 2")
                )
            }
            .frame(height: 26)

            // Line 2 (26pt): Option 2 — Selected Timeline card: ⇧↩ paste plain directly + Clear
            HStack(spacing: 6) {
                HStack(spacing: 5) {
                    optionPillBadge(L10n.tr("lab.m1.option2Badge", default: "Option 2"))
                    Text(L10n.tr("lab.m1.option2Context", default: "Selected Timeline card:"))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    labChord([.shift, .returnKey])
                    Text(L10n.tr("lab.m1.option2Action", default: "paste plain directly"))
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                }
                .fixedSize(horizontal: true, vertical: false)

                Spacer(minLength: 4)

                // Always mounted in layout so pasting text never nudges any keycap or text box.
                Button(L10n.tr("lab.clearBox", default: "Clear")) {
                    controller.clearRichPracticeEditor()
                }
                .buttonStyle(.borderless)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .opacity(hasText ? 1 : 0)
                .disabled(!hasText)
                .allowsHitTesting(hasText)
            }
            .frame(height: 26)

            // Row 3 (72pt): Locked-Height Rich Practice Editor (26 + 5 + 26 + 5 + 72 = 134pt)
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(nsColor: .textBackgroundColor))
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(
                                state.didPastePlainText
                                    ? Color.green.opacity(0.65)
                                    : Color.accentColor.opacity(0.45),
                                lineWidth: 1.2
                            )
                    }

                if !hasText {
                    Text(
                        L10n.tr(
                            "lab.m1.livePlaceholder",
                            default: "Rich clip ready! Try Option 1 here (⌘V vs ⌃⌘V), or Option 2 by clicking a card on the Timeline below and pressing ⇧↩…"
                        )
                    )
                    .font(.system(size: 11.5))
                    .foregroundStyle(.tertiary)
                    .lineLimit(2)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .allowsHitTesting(false)
                }

                LabRichPracticeTextView(
                    attributedText: $controller.richPracticeAttributedText,
                    focusToken: controller.richEditorFocusToken,
                    pendingPlainText: controller.pendingPlainInsertText,
                    pendingPlainToken: controller.pendingPlainInsertToken,
                    onObservedRichPaste: {
                        controller.noteFormattedPasteInRichEditor()
                    },
                    onObservedPlainPaste: { plain in
                        controller.notePlainPasteInRichEditor(text: plain)
                    }
                )
                .padding(2)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 72)
        }
    }

    private func optionPillBadge(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(
                Color.primary.opacity(0.06),
                in: RoundedRectangle(cornerRadius: 4.5, style: .continuous)
            )
            .frame(minWidth: 52)
    }

    // MARK: - Module 2: ⌘-Click Multi-Select Sequential Paste (Locked 2-Row Geometry)

    private var multiSelectLiveCoach: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                HStack(spacing: 5) {
                    Text(L10n.tr("lab.m2.livePromptPrefix", default: "Hold"))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    labKeycap(.command, minWidth: 26)
                    Text(L10n.tr("lab.m2.livePromptMid", default: "and click multiple cards, then"))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    labKeycap(.returnKey, minWidth: 32, in: [.returnKey])
                }
                .fixedSize(horizontal: true, vertical: false)

                Spacer(minLength: 4)

                moduleStatusPill(
                    completed: state.isCurrentModuleCompleted,
                    activeText: multiSelectLiveStatusText
                )
            }
            .frame(height: 28)

            HStack(spacing: 10) {
                // Left: Real-time selection mirror from bottom Timeline
                VStack(alignment: .leading, spacing: 5) {
                    Text(L10n.tr("lab.m2.liveSelectionHeader", default: "Timeline Selection Order"))
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    if state.liveSelectedTitles.isEmpty {
                        Text(L10n.tr("lab.m2.liveEmptySelection", default: "⌘-click cards on the Timeline below…"))
                            .font(.system(size: 11.5))
                            .foregroundStyle(.tertiary)
                            .lineLimit(2)
                    } else {
                        VStack(alignment: .leading, spacing: 3.5) {
                            ForEach(Array(state.liveSelectedTitles.prefix(3).enumerated()), id: \.offset) { idx, title in
                                HStack(spacing: 5) {
                                    Text("\(idx + 1)")
                                        .font(.system(size: 10, weight: .bold).monospacedDigit())
                                        .foregroundStyle(.white)
                                        .frame(width: 15, height: 15)
                                        .background(Color.accentColor, in: Circle())
                                    Text(title)
                                        .font(.system(size: 11.5, weight: .medium))
                                        .lineLimit(1)
                                }
                            }
                        }
                    }

                    Spacer(minLength: 0)

                    if state.multiSelectNeedsMoreWarning {
                        Text(L10n.tr("lab.m2.needTwoWarning", default: "⌘-click at least 2 cards first"))
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundStyle(.orange)
                            .lineLimit(1)
                    }
                }
                .padding(8)
                .frame(width: 226, height: 98, alignment: .topLeading)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color(nsColor: .windowBackgroundColor).opacity(0.75))
                )

                // Right: Sequential Paste Output Box
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.tr("lab.m2.outputHeader", default: "Sequential Paste Output"))
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    if state.multiPastedLines.isEmpty {
                        HStack(spacing: 4) {
                            Text(
                                state.liveSelectedTitles.count >= 2
                                    ? L10n.tr("lab.m2.readyPressReturn", default: "Ready! Press Return on the Timeline…")
                                    : L10n.tr("lab.m2.outputPlaceholder", default: "Selected clips will paste here in order…")
                            )
                            .font(.system(size: 11.5))
                            .foregroundStyle(state.liveSelectedTitles.count >= 2 ? Color.accentColor : Color.secondary.opacity(0.65))
                            .lineLimit(2)
                            Spacer(minLength: 0)
                        }
                        .padding(.top, 4)
                    } else {
                        VStack(alignment: .leading, spacing: 3) {
                            ForEach(Array(state.multiPastedLines.prefix(3).enumerated()), id: \.offset) { idx, line in
                                HStack(spacing: 6) {
                                    Text("\(idx + 1).")
                                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                        .foregroundStyle(.green)
                                    Text(line)
                                        .font(.system(size: 11.5, weight: .medium))
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(8)
                .frame(maxWidth: .infinity)
                .frame(height: 98, alignment: .topLeading)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color(nsColor: .textBackgroundColor))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(
                                    state.multiPastedLines.isEmpty
                                        ? Color.primary.opacity(0.10)
                                        : Color.green.opacity(0.65),
                                    lineWidth: 1.1
                                )
                        }
                )
            }
            .frame(height: 98)
        }
    }

    private var multiSelectLiveStatusText: String {
        switch state.liveSelectedTitles.count {
        case 0:
            return L10n.tr("lab.m2.liveCountZero", default: "Select at least 2")
        case 1:
            return L10n.tr("lab.m2.liveCountOne", default: "1 selected · click 1 more")
        default:
            return L10n.tr("lab.m2.step2Hint", default: "Step 2: Press Return to paste in order")
        }
    }

    // MARK: - Module 3: ⇧⌘C Real Right-Edge Paste Stack Queue (Locked 3-Row Geometry)

    private var pasteStackLiveCoach: some View {
        let hasFieldText = state.stackFormFields.contains(where: { !$0.isEmpty })

        return VStack(alignment: .leading, spacing: 11) {
            // Row 1 (28pt): Locked Step Chords + Fixed-Height Right Queue Status
            HStack(spacing: 8) {
                HStack(spacing: 5) {
                    stepCheckBadge(done: state.isStackOpen || state.maxObservedStackDepth > 0, number: 1)
                    labChord([.shift, .command, .c])

                    Image(systemName: "chevron.right")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.tertiary)

                    stepCheckBadge(done: state.maxObservedStackDepth >= 2, number: 2)
                    labChord([.command, .c])

                    Image(systemName: "chevron.right")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.tertiary)

                    stepCheckBadge(done: state.isCurrentModuleCompleted, number: 3)
                    labChord([.command, .v])
                }
                .fixedSize(horizontal: true, vertical: false)

                Spacer(minLength: 4)

                Group {
                    if !state.isStackOpen && state.maxObservedStackDepth == 0 {
                        Button(L10n.tr("stack.open", default: "Open Paste Stack")) {
                            controller.toggleRealPasteStack()
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                    } else {
                        Text(
                            L10n.tr(
                                "lab.m3.liveQueueBadge",
                                default: "Right Stack: %lld · %@",
                                state.stackQueue.count,
                                state.isStackFIFO ? "FIFO" : "LIFO"
                            )
                        )
                        .font(.system(size: 11, weight: .semibold).monospacedDigit())
                        .foregroundStyle(Color.accentColor)
                        .lineLimit(1)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2.5)
                        .background(Color.accentColor.opacity(0.12), in: Capsule())
                    }
                }
                .fixedSize(horizontal: true, vertical: false)
            }
            .frame(height: 28)

            // Row 2 (28pt): Source Chips + Always-Mounted Clear Button
            HStack(spacing: 8) {
                Text(L10n.tr("lab.m3.copySourceLabel", default: "Copy into Stack:"))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)

                ForEach(Array(controller.stackSampleSnippets.enumerated()), id: \.offset) { idx, item in
                    let copied = state.copiedSnippetIndices.contains(idx)
                    Button {
                        controller.copyStackSnippet(index: idx)
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: copied ? "checkmark.circle.fill" : "doc.on.doc")
                                .font(.system(size: 10.5))
                                .foregroundStyle(copied ? Color.green : Color.accentColor)
                                .frame(width: 12)
                            Text("\(item.label): \(item.value)")
                                .font(.system(size: 11, weight: .medium))
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(Color(nsColor: .windowBackgroundColor))
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .stroke(
                                    copied ? Color.green.opacity(0.45) : Color.primary.opacity(0.12),
                                    lineWidth: 1
                                )
                        }
                    }
                    .buttonStyle(.plain)
                    .fixedSize(horizontal: true, vertical: false)
                }

                Spacer(minLength: 4)

                Button(L10n.tr("lab.clearBox", default: "Clear")) {
                    controller.clearStackPracticeFields()
                }
                .buttonStyle(.borderless)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .opacity(hasFieldText ? 1 : 0)
                .disabled(!hasFieldText)
                .allowsHitTesting(hasFieldText)
            }
            .frame(height: 28)

            // Row 3 (34pt): Two Equal-Width Target Form Fields
            HStack(spacing: 10) {
                ForEach(Array(controller.stackSampleSnippets.enumerated()), id: \.offset) { idx, item in
                    let value = state.stackFormFields.indices.contains(idx) ? state.stackFormFields[idx] : ""
                    let isFilled = !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

                    HStack(spacing: 6) {
                        Text(item.label)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)

                        LabStackPracticeField(
                            text: Binding(
                                get: {
                                    controller.state.stackFormFields.indices.contains(idx)
                                        ? controller.state.stackFormFields[idx]
                                        : ""
                                },
                                set: { newVal in
                                    controller.handleStackFieldTextChanged(index: idx, newValue: newVal)
                                }
                            ),
                            placeholder: L10n.tr("lab.m3.pressCmdVHere", default: "Click & press ⌘V"),
                            shouldFocus: controller.activeStackFieldFocus == idx,
                            onFocused: {
                                if controller.activeStackFieldFocus != idx {
                                    controller.activeStackFieldFocus = idx
                                }
                            },
                            onStageBeforePasteIfNeeded: {
                                _ = controller.stageNextFromRealStackForInProcessFallback()
                            }
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .padding(.horizontal, 9)
                    .frame(maxWidth: .infinity)
                    .frame(height: 34)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color(nsColor: .textBackgroundColor))
                            .overlay {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(
                                        isFilled
                                            ? Color.green.opacity(0.65)
                                            : (controller.activeStackFieldFocus == idx ? Color.accentColor : Color.primary.opacity(0.12)),
                                        lineWidth: 1.1
                                    )
                            }
                    )
                }
            }
            .frame(height: 34)
        }
    }

    // MARK: - Footer Bar (Fixed 26pt Height)

    private var footerBar: some View {
        HStack(spacing: 10) {
            if !controller.accessibilityTrusted && state.currentModule != .previewAndEdit {
                HStack(spacing: 5) {
                    Image(systemName: "hand.raised.circle")
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                    Text(L10n.tr("lab.axOptionalHint", default: "Auto-paste into external apps requires Accessibility."))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Button(L10n.tr("action.enablePaste", default: "Enable Direct Paste")) {
                        controller.openAccessibilitySettings()
                    }
                    .buttonStyle(.link)
                    .font(.system(size: 11, weight: .medium))
                }
            } else {
                Text(footerHintText)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            Button(L10n.tr("common.close", default: "Close")) {
                controller.finish()
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .fixedSize(horizontal: true, vertical: false)

            Button {
                if state.currentModule != .pasteStack {
                    controller.advanceOrFinish()
                } else {
                    controller.finish()
                }
            } label: {
                Text(
                    state.currentModule != .pasteStack
                        ? L10n.tr("lab.nextSkill", default: "Next Skill →")
                        : L10n.tr("lab.doneButton", default: "Done")
                )
                .frame(minWidth: 72)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
            .fixedSize(horizontal: true, vertical: false)
        }
    }

    private var footerHintText: String {
        switch state.currentModule {
        case .previewAndEdit:
            return L10n.tr("lab.m0.footerTip", default: "Tip: Space also previews images (with OCR text) and web links.")
        case .plainPaste:
            return L10n.tr("lab.m1.footerTip", default: "Tip: ⌃⌘V strips styles once without overwriting your rich clipboard.")
        case .multiSelect:
            return L10n.tr("lab.m2.footerTip", default: "Tip: Press ⇧↩ after multi-selecting to paste all clips as plain text.")
        case .pasteStack:
            return L10n.tr("lab.m3.footerTip", default: "Tip: Click the ↑/↓ arrow on the right Stack panel to flip FIFO / LIFO order.")
        }
    }

    // MARK: - Small Reusable Subviews

    private func moduleStatusPill(completed: Bool, activeText: String) -> some View {
        Text(
            completed
                ? L10n.tr("lab.completedTag", default: "Completed ✓")
                : activeText
        )
        .font(.system(size: 11, weight: .semibold))
        .foregroundStyle(completed ? Color.green : Color.accentColor)
        .lineLimit(1)
        .transaction { $0.animation = nil }
    }

    private func stepCheckBadge(done: Bool, number: Int) -> some View {
        ZStack {
            Circle()
                .fill(done ? Color.green : Color.primary.opacity(0.08))
                .frame(width: 17, height: 17)
            if done {
                Image(systemName: "checkmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.white)
            } else {
                Text("\(number)")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 17, height: 17)
    }

    private func labKeycap(
        _ token: InteractiveKeyToken,
        minWidth: CGFloat = 26,
        in chord: [InteractiveKeyToken]? = nil
    ) -> some View {
        InteractiveKeycapView(
            token: token,
            state: state.visualState(for: token, in: chord),
            minWidth: minWidth,
            height: 24,
            size: .compact
        )
    }

    private func labChord(_ tokens: [InteractiveKeyToken]) -> some View {
        HStack(spacing: 3.5) {
            ForEach(tokens, id: \.self) { token in
                labKeycap(
                    token,
                    minWidth: token == .returnKey ? 32 : 25,
                    in: tokens
                )
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }
}

// MARK: - Real Rich-Text Practice Editor (Module 1: ⌘V vs ⌃⌘V / ⇧↩)

private struct LabRichPracticeTextView: NSViewRepresentable {
    @Binding var attributedText: NSAttributedString
    var focusToken: Int
    var pendingPlainText: String?
    var pendingPlainToken: Int
    var onObservedRichPaste: () -> Void
    var onObservedPlainPaste: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = PasteForwardingScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = false

        let textView = PasteInspectingNSTextView()
        textView.minSize = NSSize(width: 0, height: 40)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.containerSize = NSSize(width: 500, height: CGFloat.greatestFiniteMagnitude)
        textView.textContainer?.widthTracksTextView = true

        textView.delegate = context.coordinator
        textView.isRichText = true
        textView.importsGraphics = false
        textView.allowsUndo = true
        textView.isEditable = true
        textView.isSelectable = true
        textView.drawsBackground = false
        textView.insertionPointColor = .controlAccentColor
        textView.textContainerInset = NSSize(width: 6, height: 6)
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.typingAttributes = Self.cleanTypingAttributes
        textView.onPasteEvaluated = { [weak coordinator = context.coordinator] isPlain, text in
            if isPlain {
                coordinator?.parent.onObservedPlainPaste(text)
            } else {
                coordinator?.parent.onObservedRichPaste()
            }
        }

        scrollView.documentView = textView
        context.coordinator.textView = textView
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let textView = scrollView.documentView as? PasteInspectingNSTextView else { return }

        if attributedText.length == 0 && textView.string.isEmpty == false && pendingPlainToken == context.coordinator.lastPlainToken {
            textView.textStorage?.setAttributedString(NSAttributedString())
            textView.typingAttributes = Self.cleanTypingAttributes
        }

        if pendingPlainToken != context.coordinator.lastPlainToken {
            context.coordinator.lastPlainToken = pendingPlainToken
            if let plain = pendingPlainText, !plain.isEmpty {
                textView.appendCleanPlainSample(plain)
                context.coordinator.syncBinding()
            }
        }

        if focusToken != context.coordinator.lastFocusToken {
            DispatchQueue.main.async {
                guard let window = textView.window else { return }
                context.coordinator.lastFocusToken = focusToken
                if !window.isKeyWindow {
                    window.makeKey()
                }
                window.makeFirstResponder(textView)
            }
        }
    }

    static var cleanTypingAttributes: [NSAttributedString.Key: Any] {
        [
            .font: NSFont.systemFont(ofSize: 13, weight: .regular),
            .foregroundColor: NSColor.labelColor
        ]
    }

    @MainActor
    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: LabRichPracticeTextView
        weak var textView: PasteInspectingNSTextView?
        var lastFocusToken: Int = -1
        var lastPlainToken: Int = 0

        init(_ parent: LabRichPracticeTextView) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            syncBinding()
        }

        func syncBinding() {
            guard let textView, let storage = textView.textStorage else { return }
            parent.attributedText = NSAttributedString(attributedString: storage)
        }
    }
}

private final class PasteForwardingScrollView: NSScrollView {
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if flags == [.command],
           Int(event.keyCode) == kVK_ANSI_V,
           let tv = documentView as? NSTextView,
           window?.firstResponder === tv {
            tv.paste(nil)
            return true
        }
        return super.performKeyEquivalent(with: event)
    }
}

private final class PasteInspectingNSTextView: NSTextView {
    var onPasteEvaluated: ((_ isPlain: Bool, _ plainString: String) -> Void)?

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard let window else { return }
        DispatchQueue.main.async { [weak self, weak window] in
            guard let self, let window else { return }
            if !window.isKeyWindow {
                window.makeKey()
            }
            window.makeFirstResponder(self)
        }
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if flags == [.command], Int(event.keyCode) == kVK_ANSI_V {
            paste(nil)
            return true
        }
        return super.performKeyEquivalent(with: event)
    }

    override func paste(_ sender: Any?) {
        let pb = NSPasteboard.general
        let types = pb.types ?? []
        let hasRich = types.contains(.rtf) || types.contains(.html)
        let plain = pb.string(forType: .string) ?? ""

        if hasRich {
            if !string.isEmpty {
                textStorage?.setAttributedString(NSAttributedString())
            }
            super.paste(sender)
            typingAttributes = LabRichPracticeTextView.cleanTypingAttributes
            if let delegate = delegate as? LabRichPracticeTextView.Coordinator {
                delegate.syncBinding()
            }
            onPasteEvaluated?(false, plain)
        } else {
            appendCleanPlainSample(plain)
            if let delegate = delegate as? LabRichPracticeTextView.Coordinator {
                delegate.syncBinding()
            }
            if !plain.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                onPasteEvaluated?(true, plain)
            }
        }
    }

    func appendCleanPlainSample(_ plain: String) {
        guard !plain.isEmpty, let storage = textStorage else { return }
        let prefix = storage.length > 0 ? "\n" : ""
        let cleanRun = NSAttributedString(
            string: prefix + plain,
            attributes: LabRichPracticeTextView.cleanTypingAttributes
        )
        storage.append(cleanRun)
        typingAttributes = LabRichPracticeTextView.cleanTypingAttributes
        let end = storage.length
        setSelectedRange(NSRange(location: end, length: 0))
        scrollRangeToVisible(NSRange(location: end, length: 0))
    }
}

// MARK: - Real Paste Stack Target Field (Module 3)

private struct LabStackPracticeField: NSViewRepresentable {
    @Binding var text: String
    var placeholder: String
    var shouldFocus: Bool
    var onFocused: () -> Void
    var onStageBeforePasteIfNeeded: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> StackInterceptNSTextField {
        let field = StackInterceptNSTextField()
        field.isBordered = false
        field.drawsBackground = false
        field.focusRingType = .none
        field.font = .systemFont(ofSize: 12, weight: .medium)
        field.placeholderString = placeholder
        field.lineBreakMode = .byTruncatingTail
        field.delegate = context.coordinator
        field.onFocusGained = { [weak coordinator = context.coordinator] in
            coordinator?.parent.onFocused()
        }
        field.onCommandVPressed = { [weak coordinator = context.coordinator] in
            coordinator?.parent.onStageBeforePasteIfNeeded()
        }
        field.onEditorPasted = { [weak coordinator = context.coordinator] newText in
            coordinator?.parent.text = newText
        }
        return field
    }

    func updateNSView(_ nsView: StackInterceptNSTextField, context: Context) {
        context.coordinator.parent = self
        nsView.placeholderString = placeholder
        let liveText = (nsView.currentEditor() as? NSTextView)?.string ?? nsView.stringValue
        if liveText != text {
            nsView.stringValue = text
            if let editor = nsView.currentEditor() as? NSTextView {
                editor.string = text
            }
        }
        if shouldFocus {
            DispatchQueue.main.async {
                guard let window = nsView.window else { return }
                if !window.isKeyWindow {
                    window.makeKey()
                }
                if nsView.currentEditor() == nil {
                    window.makeFirstResponder(nsView)
                }
            }
        }
    }

    @MainActor
    final class Coordinator: NSObject, NSTextFieldDelegate {
        var parent: LabStackPracticeField

        init(_ parent: LabStackPracticeField) {
            self.parent = parent
        }

        func controlTextDidBeginEditing(_ obj: Notification) {
            parent.onFocused()
        }

        func controlTextDidChange(_ obj: Notification) {
            guard let field = obj.object as? NSTextField else { return }
            parent.text = field.stringValue
        }
    }
}

private final class StackInterceptNSTextField: NSTextField {
    var onFocusGained: (() -> Void)?
    var onCommandVPressed: (() -> Void)?
    var onEditorPasted: ((String) -> Void)?

    override func becomeFirstResponder() -> Bool {
        let ok = super.becomeFirstResponder()
        if ok {
            onFocusGained?()
        }
        return ok
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if flags == [.command],
           Int(event.keyCode) == kVK_ANSI_V,
           let editor = currentEditor() as? NSTextView {
            onCommandVPressed?()
            let pasted = NSPasteboard.general.string(forType: .string) ?? ""
            if !pasted.isEmpty {
                editor.string = pasted
                editor.setSelectedRange(NSRange(location: (pasted as NSString).length, length: 0))
                self.stringValue = pasted
                editor.didChangeText()
                onEditorPasted?(pasted)
            } else {
                editor.paste(nil)
                let updated = editor.string
                self.stringValue = updated
                onEditorPasted?(updated)
            }
            return true
        }
        return super.performKeyEquivalent(with: event)
    }
}
