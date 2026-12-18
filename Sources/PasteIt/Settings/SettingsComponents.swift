import SwiftUI
import PasteItCore

// MARK: - Selectable Visual Option Card

struct SettingsVisualOptionCard<Illustration: View>: View {
    let title: String
    let subtitle: String
    var badge: String? = nil
    var illustrationHeight: CGFloat = 62
    let isSelected: Bool
    let action: () -> Void
    @ViewBuilder let illustration: () -> Illustration

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                illustration()
                    .frame(maxWidth: .infinity)
                    .frame(height: illustrationHeight)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(isSelected ? Color.accentColor.opacity(0.08) : Color.primary.opacity(0.04))
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(
                                isSelected ? Color.accentColor.opacity(0.22) : Color.primary.opacity(0.07),
                                lineWidth: 1
                            )
                    }

                HStack(spacing: 6) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(isSelected ? Color.accentColor : Color.secondary.opacity(0.6))

                    Text(title)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Spacer(minLength: 4)

                    if let badge {
                        Text(badge)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(isSelected ? Color.accentColor : .secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                (isSelected ? Color.accentColor.opacity(0.14) : Color.primary.opacity(0.06)),
                                in: Capsule()
                            )
                    }
                }

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(11)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(
                        isSelected
                            ? Color.accentColor.opacity(0.05)
                            : Color(nsColor: .controlBackgroundColor).opacity(isHovered ? 0.9 : 0.55)
                    )
            )
            .overlay {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .stroke(
                        isSelected
                            ? Color.accentColor
                            : Color.primary.opacity(isHovered ? 0.22 : 0.11),
                        lineWidth: isSelected ? 1.5 : 1
                    )
            }
            .contentShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Micro-Schematics

/// Zero-text pure geometric micro-motion schematic (CleanShot X / Apple Trackpad style).
/// Left (`Direct Paste`): clip tile glides straight into the document and reveals a blue line at the caret.
/// Right (`Copy Only`): clip tile glides into and pulses the clipboard icon, while the dashed document waits empty.
struct PrimaryActionSchematicView: View {
    let action: TimelinePrimaryAction
    let isSelected: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var isFlying = false
    @State private var isLanded = false
    @State private var isBadgePopped = false
    @State private var isResetting = false
    @State private var caretVisible = true

    private var activeTint: Color {
        isSelected ? Color.accentColor : Color.primary.opacity(0.62)
    }

    var body: some View {
        Group {
            if action == .paste {
                directPasteStage
            } else {
                copyOnlyStage
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .accessibilityHidden(true)
        .task(id: reduceMotion) {
            if reduceMotion {
                isFlying = false
                isLanded = true
                isBadgePopped = false
                isResetting = false
                caretVisible = true
                return
            }

            isFlying = false
            isLanded = false
            isBadgePopped = false
            isResetting = false

            while !Task.isCancelled {
                // Phase 0: ready at origin
                try? await Task.sleep(for: .milliseconds(420))
                guard !Task.isCancelled else { break }

                // Phase 1a: clip tile glides out toward destination
                withAnimation(.timingCurve(0.22, 1.0, 0.36, 1.0, duration: 0.56)) {
                    isFlying = true
                }

                // Phase 1b: destination receives the clip (line expands or clipboard pops)
                try? await Task.sleep(for: .milliseconds(210))
                guard !Task.isCancelled else { break }
                withAnimation(.spring(response: 0.42, dampingFraction: 0.76)) {
                    isLanded = true
                    isBadgePopped = true
                }

                try? await Task.sleep(for: .milliseconds(240))
                guard !Task.isCancelled else { break }
                withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                    isBadgePopped = false
                }

                // Hold landed result so the eye clearly reads the outcome
                try? await Task.sleep(for: .milliseconds(1250))
                guard !Task.isCancelled else { break }

                // Phase 2: soft reset for next cycle
                withAnimation(.easeInOut(duration: 0.24)) {
                    isLanded = false
                    isResetting = true
                }
                try? await Task.sleep(for: .milliseconds(250))
                guard !Task.isCancelled else { break }

                isFlying = false
                withAnimation(.easeOut(duration: 0.22)) {
                    isResetting = false
                }
            }
        }
        .task {
            guard !reduceMotion else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(520))
                guard !Task.isCancelled else { break }
                withAnimation(.easeInOut(duration: 0.16)) {
                    caretVisible.toggle()
                }
            }
        }
    }

    private var directPasteStage: some View {
        HStack(spacing: 26) {
            // Source clip tile + flying clone
            ZStack {
                clipTile(width: 44, height: 30, primaryColor: activeTint, highlightedBorder: false)

                if !reduceMotion {
                    clipTile(width: 44, height: 30, primaryColor: activeTint, highlightedBorder: true)
                        .scaleEffect(isFlying ? 0.88 : 1.0)
                        .offset(x: isFlying ? 68 : 0, y: isFlying ? -10 : 0)
                        .opacity(isFlying || isResetting ? 0 : 1)
                }
            }
            .offset(y: 4)

            // Target document surface receiving the pasted line directly
            VStack(alignment: .leading, spacing: 6) {
                VStack(alignment: .leading, spacing: 4) {
                    Capsule()
                        .fill(Color.primary.opacity(0.13))
                        .frame(width: 54, height: 3.5)
                    Capsule()
                        .fill(Color.primary.opacity(0.10))
                        .frame(width: 38, height: 3.5)
                }

                HStack(spacing: 2) {
                    Capsule()
                        .fill(activeTint)
                        .frame(width: isLanded ? 46 : 0, height: 4.5)
                        .opacity(isLanded ? 1 : 0)

                    RoundedRectangle(cornerRadius: 1)
                        .fill(isSelected ? Color.accentColor : Color.secondary)
                        .frame(width: 1.8, height: 11)
                        .opacity(caretVisible ? 1 : 0.2)

                    Spacer(minLength: 0)
                }
                .frame(height: 12)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(width: 94, height: 52)
            .background(
                Color(nsColor: .textBackgroundColor),
                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(
                        isSelected
                            ? Color.accentColor.opacity(isLanded ? 0.85 : 0.50)
                            : Color.primary.opacity(0.16),
                        lineWidth: isSelected ? 1.25 : 1
                    )
            }
            .shadow(color: Color.black.opacity(0.05), radius: 3, y: 1)
            .offset(y: -3)
        }
    }

    private var copyOnlyStage: some View {
        HStack(spacing: 14) {
            // Source clip tile + flying clone stopping at the clipboard icon
            ZStack {
                clipTile(
                    width: 38,
                    height: 28,
                    primaryColor: Color.primary.opacity(0.45),
                    highlightedBorder: false
                )

                if !reduceMotion {
                    clipTile(
                        width: 38,
                        height: 28,
                        primaryColor: activeTint,
                        highlightedBorder: true
                    )
                    .scaleEffect(isFlying ? 0.82 : 1.0)
                    .offset(x: isFlying ? 44 : 0, y: 0)
                    .opacity(isFlying || isResetting ? 0 : 1)
                }
            }

            // Center Clipboard Badge (pulses when clip arrives)
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(nsColor: .controlBackgroundColor))
                    .frame(width: 34, height: 36)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(
                                isLanded
                                    ? (isSelected ? Color.accentColor : Color.primary.opacity(0.35))
                                    : Color.primary.opacity(0.15),
                                lineWidth: isLanded && isSelected ? 1.3 : 1
                            )
                    }
                    .shadow(color: Color.black.opacity(0.04), radius: 2, y: 1)

                Image(systemName: isLanded ? "clipboard.fill" : "clipboard")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(
                        isLanded
                            ? (isSelected ? Color.accentColor : Color.primary.opacity(0.75))
                            : Color.secondary
                    )
            }
            .scaleEffect(isBadgePopped ? 1.14 : 1.0)

            // Dimmed, dashed target document waiting unchanged
            VStack(alignment: .leading, spacing: 7) {
                Capsule()
                    .fill(Color.primary.opacity(0.11))
                    .frame(width: 32, height: 3.5)

                HStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color.secondary.opacity(0.65))
                        .frame(width: 1.6, height: 10)
                        .opacity(caretVisible ? 0.9 : 0.2)
                    Spacer(minLength: 0)
                }
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 8)
            .frame(width: 58, height: 44)
            .background(
                Color(nsColor: .textBackgroundColor).opacity(0.55),
                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(
                        Color.primary.opacity(0.16),
                        style: StrokeStyle(lineWidth: 1, dash: [3.5, 2.5])
                    )
            }
            .opacity(0.72)
        }
    }

    private func clipTile(
        width: CGFloat,
        height: CGFloat,
        primaryColor: Color,
        highlightedBorder: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Capsule()
                .fill(primaryColor)
                .frame(width: width * 0.54, height: 3.5)
            Capsule()
                .fill(Color.primary.opacity(0.16))
                .frame(width: width * 0.34, height: 3)
        }
        .padding(.horizontal, 7)
        .frame(width: width, height: height, alignment: .leading)
        .background(
            Color(nsColor: .controlBackgroundColor),
            in: RoundedRectangle(cornerRadius: 6.5, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 6.5, style: .continuous)
                .stroke(
                    highlightedBorder
                        ? (isSelected ? Color.accentColor.opacity(0.7) : Color.primary.opacity(0.28))
                        : Color.primary.opacity(0.15),
                    lineWidth: highlightedBorder ? 1.1 : 0.9
                )
        }
        .shadow(color: Color.black.opacity(highlightedBorder ? 0.08 : 0.03), radius: 2, y: 1)
    }
}

struct StackDirectionSchematicView: View {
    let isFIFO: Bool
    let isSelected: Bool

    private var sequence: [Int] {
        isFIFO ? [1, 2, 3] : [3, 2, 1]
    }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Array(sequence.enumerated()), id: \.offset) { index, number in
                if index > 0 {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundStyle(.tertiary)
                }

                let isFirstOut = index == 0
                Text("\(number)")
                    .font(.system(size: 11.5, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        isFirstOut
                            ? (isSelected ? Color.white : Color.primary)
                            : Color.secondary
                    )
                    .frame(width: 24, height: 22)
                    .background(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(
                                isFirstOut
                                    ? (isSelected ? Color.accentColor : Color.primary.opacity(0.16))
                                    : Color(nsColor: .controlBackgroundColor)
                            )
                    )
                    .overlay {
                        if !isFirstOut {
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .stroke(Color.primary.opacity(0.14), lineWidth: 0.8)
                        }
                    }
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Storage Telemetry Bar & Quota Picker

struct StorageTelemetrySectionView: View {
    let summary: StorageUsageSummary
    let clipCount: Int
    @Binding var maxBlobMegabytes: Int
    let onPruneNow: () -> Void

    private var segments: (blobs: Double, thumbnails: Double, database: Double) {
        summary.normalizedSegments(limitMegabytes: maxBlobMegabytes)
    }

    private var isCustomQuota: Bool {
        !StorageLimitPreset.allCases.contains(where: { $0.megabytes == maxBlobMegabytes })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(Self.formatBytes(summary.totalBytes))
                            .font(.system(.title3, design: .rounded).weight(.bold))
                            .monospacedDigit()

                        Text(
                            L10n.tr(
                                "settings.storageQuotaSummary",
                                default: "of %@ attachment limit · %lld clips",
                                StorageLimitPreset.formatMegabytes(maxBlobMegabytes),
                                clipCount
                            )
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Button(L10n.tr("settings.pruneNow", default: "Prune Now"), action: onPruneNow)
                    .controlSize(.small)
            }

            // Segmented capsule usage bar
            GeometryReader { proxy in
                let totalWidth = max(0, proxy.size.width)
                let blobsWidth = totalWidth * segments.blobs
                let thumbsWidth = totalWidth * segments.thumbnails
                let dbWidth = totalWidth * segments.database

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.primary.opacity(0.08))

                    HStack(spacing: 1.5) {
                        if summary.blobsBytes > 0 {
                            Rectangle()
                                .fill(Color.blue.gradient)
                                .frame(width: max(4, blobsWidth))
                        }
                        if summary.thumbnailsBytes > 0 {
                            Rectangle()
                                .fill(Color.teal.gradient)
                                .frame(width: max(3, thumbsWidth))
                        }
                        if summary.databaseBytes > 0 {
                            Rectangle()
                                .fill(Color.indigo.gradient)
                                .frame(width: max(3, dbWidth))
                        }
                    }
                    .clipShape(Capsule())
                }
            }
            .frame(height: 10)
            .accessibilityHidden(true)

            // Legend
            HStack(spacing: 14) {
                legendDot(
                    color: .blue,
                    title: L10n.tr("settings.storageAttachments", default: "Attachments"),
                    bytes: summary.blobsBytes
                )
                legendDot(
                    color: .teal,
                    title: L10n.tr("settings.storageThumbnails", default: "Thumbnails"),
                    bytes: summary.thumbnailsBytes
                )
                legendDot(
                    color: .indigo,
                    title: L10n.tr("settings.storageDatabase", default: "Text & Index"),
                    bytes: summary.databaseBytes
                )
                Spacer()
            }

            Divider()

            // Preset quota pills replacing tedious 128 MB stepper
            HStack {
                Text(L10n.tr("settings.storageLimitLabel", default: "Attachment storage limit"))
                    .font(.body)

                Spacer()

                Picker("", selection: $maxBlobMegabytes) {
                    if isCustomQuota {
                        Text(StorageLimitPreset.formatMegabytes(maxBlobMegabytes))
                            .tag(maxBlobMegabytes)
                    }
                    ForEach(StorageLimitPreset.allCases) { preset in
                        Text(preset.label).tag(preset.megabytes)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(maxWidth: 320)
            }
        }
        .padding(.vertical, 4)
    }

    private func legendDot(color: Color, title: String, bytes: Int64) -> some View {
        HStack(spacing: 5) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)
            Text("\(title) \(Self.formatBytes(bytes))")
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }

    private static func formatBytes(_ bytes: Int64) -> String {
        if bytes < 1024 {
            return "0 KB"
        }
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        formatter.includesUnit = true
        formatter.isAdaptive = true
        return formatter.string(fromByteCount: bytes)
    }
}

// MARK: - About Guide Card

struct AboutGuideCardView: View {
    let symbol: String
    let tint: Color
    let badge: String
    let title: String
    let subtitle: String
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: symbol)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(tint)
                        .frame(width: 28, height: 28)
                        .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 7, style: .continuous))

                    Spacer()

                    Text(badge)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(tint)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2.5)
                        .background(tint.opacity(0.12), in: Capsule())
                }

                Text(title)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(nsColor: .controlBackgroundColor).opacity(isHovered ? 0.95 : 0.55))
            )
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(
                        isHovered ? Color.accentColor.opacity(0.45) : Color.primary.opacity(0.10),
                        lineWidth: 1
                    )
            }
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}

// MARK: - Sidebar Bottom Live Status Card

struct SidebarStatusFooterView: View {
    let isCapturePaused: Bool
    let clipCount: Int
    let isMCPEnabled: Bool
    let onToggleCapture: () -> Void

    var body: some View {
        HStack(spacing: 9) {
            Circle()
                .fill(isCapturePaused ? Color.orange : Color.green)
                .frame(width: 8, height: 8)
                .shadow(
                    color: (isCapturePaused ? Color.orange : Color.green).opacity(0.45),
                    radius: 3
                )

            VStack(alignment: .leading, spacing: 1.5) {
                HStack(spacing: 5) {
                    Text(
                        isCapturePaused
                            ? L10n.tr("settings.sidebarPaused", default: "Capture Paused")
                            : L10n.tr("settings.sidebarCapturing", default: "Capturing")
                    )
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                    if isMCPEnabled {
                        Text("MCP")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(.blue)
                            .padding(.horizontal, 4.5)
                            .padding(.vertical, 1)
                            .background(Color.blue.opacity(0.14), in: Capsule())
                    }
                }

                Text(
                    L10n.tr(
                        "settings.sidebarClipCount",
                        default: "%lld clips on this Mac",
                        clipCount
                    )
                )
                .font(.caption2)
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .lineLimit(1)
            }

            Spacer(minLength: 4)

            Button(action: onToggleCapture) {
                Image(systemName: isCapturePaused ? "play.fill" : "pause.fill")
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 24, height: 24)
                    .background(Color.primary.opacity(0.07), in: Circle())
            }
            .buttonStyle(.plain)
            .help(
                isCapturePaused
                    ? L10n.tr("menu.resumeCapture", default: "Resume Capture")
                    : L10n.tr("menu.pauseCapture", default: "Pause Capture")
            )
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(Color.primary.opacity(0.05))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 0.8)
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
        .padding(.top, 6)
    }
}

// MARK: - GitHub Mark Shape

struct GitHubMarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 16.0
        let ox = rect.minX + (rect.width - 16.0 * scale) * 0.5
        let oy = rect.minY + (rect.height - 16.0 * scale) * 0.5
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: ox + x * scale, y: oy + y * scale)
        }

        var p = Path()
        p.move(to: pt(8.00, 0.00))
        p.addCurve(to: pt(0.00, 8.00), control1: pt(3.58, 0.00), control2: pt(0.00, 3.58))
        p.addCurve(to: pt(5.47, 15.59), control1: pt(0.00, 11.54), control2: pt(2.29, 14.53))
        p.addCurve(to: pt(6.02, 15.21), control1: pt(5.87, 15.66), control2: pt(6.02, 15.42))
        p.addCurve(to: pt(6.01, 13.72), control1: pt(6.02, 15.02), control2: pt(6.01, 14.39))
        p.addCurve(to: pt(3.32, 12.78), control1: pt(4.00, 14.09), control2: pt(3.48, 13.23))
        p.addCurve(to: pt(2.50, 11.65), control1: pt(3.23, 12.55), control2: pt(2.84, 11.84))
        p.addCurve(to: pt(2.49, 11.12), control1: pt(2.22, 11.50), control2: pt(1.82, 11.13))
        p.addCurve(to: pt(3.72, 11.94), control1: pt(3.12, 11.11), control2: pt(3.57, 11.70))
        p.addCurve(to: pt(6.05, 12.60), control1: pt(4.44, 13.15), control2: pt(5.59, 12.81))
        p.addCurve(to: pt(6.56, 11.53), control1: pt(6.12, 12.08), control2: pt(6.33, 11.73))
        p.addCurve(to: pt(2.92, 7.58), control1: pt(4.78, 11.33), control2: pt(2.92, 10.64))
        p.addCurve(to: pt(3.74, 5.43), control1: pt(2.92, 6.71), control2: pt(3.23, 5.99))
        p.addCurve(to: pt(3.82, 3.31), control1: pt(3.66, 5.23), control2: pt(3.38, 4.41))
        p.addCurve(to: pt(6.02, 4.13), control1: pt(3.82, 3.31), control2: pt(4.49, 3.10))
        p.addCurve(to: pt(8.02, 3.86), control1: pt(6.66, 3.95), control2: pt(7.34, 3.86))
        p.addCurve(to: pt(10.02, 4.13), control1: pt(8.70, 3.86), control2: pt(9.38, 3.95))
        p.addCurve(to: pt(12.22, 3.31), control1: pt(11.55, 3.09), control2: pt(12.22, 3.31))
        p.addCurve(to: pt(12.30, 5.43), control1: pt(12.66, 4.41), control2: pt(12.38, 5.23))
        p.addCurve(to: pt(13.12, 7.58), control1: pt(12.81, 5.99), control2: pt(13.12, 6.70))
        p.addCurve(to: pt(9.47, 11.53), control1: pt(13.12, 10.65), control2: pt(11.25, 11.33))
        p.addCurve(to: pt(10.01, 13.01), control1: pt(9.76, 11.78), control2: pt(10.01, 12.26))
        p.addCurve(to: pt(10.00, 15.21), control1: pt(10.01, 14.08), control2: pt(10.00, 14.94))
        p.addCurve(to: pt(10.55, 15.59), control1: pt(10.00, 15.42), control2: pt(10.15, 15.67))
        p.addCurve(to: pt(16.00, 8.00), control1: pt(13.71, 14.53), control2: pt(16.00, 11.54))
        p.addCurve(to: pt(8.00, 0.00), control1: pt(16.00, 3.58), control2: pt(12.42, 0.00))
        p.closeSubpath()
        return p
    }
}
