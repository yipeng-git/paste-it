import AppKit
import CoreGraphics
import Foundation
import ImageIO
import SwiftUI
import Testing
import UniformTypeIdentifiers
import PasteItCore
@testable import PasteIt

@MainActor
@Suite("README localized screenshots", .serialized)
struct ReadmeScreenshotGeneratorTests {
    private struct LocaleSpec {
        let lproj: String
        let filename: String
        let greeting: String
        let websiteURL: String
        let imageLine1: String
        let imageLine2: String
        let imageLine3: String
        let notesAppName: String
    }

    private static let specs: [LocaleSpec] = [
        .init(
            lproj: "en",
            filename: "paste-it-history-panel.png",
            greeting: "Welcome to Paste It!",
            websiteURL: "https://paste-it.app",
            imageLine1: "Welcome to Paste It!",
            imageLine2: "Clipboard history that stays on your Mac.",
            imageLine3: "Search finds text inside screenshots too.",
            notesAppName: "Notes"
        ),
        .init(
            lproj: "zh-Hans",
            filename: "paste-it-history-panel-zh-CN.png",
            greeting: "欢迎使用 Paste It！",
            websiteURL: "https://paste-it.app",
            imageLine1: "欢迎使用 Paste It！",
            imageLine2: "留在你 Mac 本地运行的剪贴板历史。",
            imageLine3: "连截图里的文字也能直接搜索。",
            notesAppName: "备忘录"
        ),
        .init(
            lproj: "zh-Hant",
            filename: "paste-it-history-panel-zh-TW.png",
            greeting: "歡迎使用 Paste It！",
            websiteURL: "https://paste-it.app",
            imageLine1: "歡迎使用 Paste It！",
            imageLine2: "只留在你 Mac 本機的剪貼簿歷史。",
            imageLine3: "連截圖裡的文字也能直接搜尋。",
            notesAppName: "備忘錄"
        ),
        .init(
            lproj: "ja",
            filename: "paste-it-history-panel-ja.png",
            greeting: "Paste It へようこそ！",
            websiteURL: "https://paste-it.app",
            imageLine1: "Paste It へようこそ！",
            imageLine2: "Mac のローカルに保存されるクリップボード履歴。",
            imageLine3: "スクリーンショット内の文字も検索できます。",
            notesAppName: "メモ"
        ),
        .init(
            lproj: "ko",
            filename: "paste-it-history-panel-ko.png",
            greeting: "Paste It에 오신 것을 환영합니다!",
            websiteURL: "https://paste-it.app",
            imageLine1: "Paste It에 오신 것을 환영합니다!",
            imageLine2: "Mac에 로컬로 저장되는 클립보드 기록.",
            imageLine3: "스크린샷 속 텍스트도 바로 검색할 수 있습니다.",
            notesAppName: "메모"
        ),
        .init(
            lproj: "fr",
            filename: "paste-it-history-panel-fr.png",
            greeting: "Bienvenue dans Paste It !",
            websiteURL: "https://paste-it.app",
            imageLine1: "Bienvenue dans Paste It !",
            imageLine2: "L’historique du presse-papiers reste sur votre Mac.",
            imageLine3: "Recherchez aussi le texte dans vos captures d’écran.",
            notesAppName: "Notes"
        ),
        .init(
            lproj: "de",
            filename: "paste-it-history-panel-de.png",
            greeting: "Willkommen bei Paste It!",
            websiteURL: "https://paste-it.app",
            imageLine1: "Willkommen bei Paste It!",
            imageLine2: "Zwischenablage-Verlauf lokal auf deinem Mac.",
            imageLine3: "Durchsucht auch Text in Bildschirmfotos.",
            notesAppName: "Notizen"
        ),
        .init(
            lproj: "es",
            filename: "paste-it-history-panel-es.png",
            greeting: "¡Bienvenido a Paste It!",
            websiteURL: "https://paste-it.app",
            imageLine1: "¡Bienvenido a Paste It!",
            imageLine2: "Tu historial del portapapeles se queda en tu Mac.",
            imageLine3: "Busca también texto dentro de capturas de pantalla.",
            notesAppName: "Notas"
        ),
        .init(
            lproj: "pl",
            filename: "paste-it-history-panel-pl.png",
            greeting: "Witaj w Paste It!",
            websiteURL: "https://paste-it.app",
            imageLine1: "Witaj w Paste It!",
            imageLine2: "Historia schowka zostaje lokalnie na Twoim Macu.",
            imageLine3: "Wyszukiwanie obejmuje też tekst na zrzutach ekranu.",
            notesAppName: "Notatki"
        ),
        .init(
            lproj: "ru",
            filename: "paste-it-history-panel-ru.png",
            greeting: "Добро пожаловать в Paste It!",
            websiteURL: "https://paste-it.app/ru",
            imageLine1: "Добро пожаловать в Paste It!",
            imageLine2: "История буфера обмена остаётся на вашем Mac.",
            imageLine3: "Поиск находит и текст внутри скриншотов.",
            notesAppName: "Заметки"
        ),
    ]

    private static let targetPixelWidth = 2240
    private static let targetPixelHeight = 640
    private static let panelPointWidth: CGFloat = 1120
    private static let panelPointHeight: CGFloat = TimelinePanelController.panelHeight

    @Test(
        .enabled(
            if: ProcessInfo.processInfo.environment["PASTEIT_RENDER_README_SCREENSHOTS"] == "1"
        )
    )
    func renderAllLocalizedReadmeScreenshots() async throws {
        let repoRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let screenshotsDir = repoRoot.appendingPathComponent("docs/screenshots", isDirectory: true)
        try FileManager.default.createDirectory(at: screenshotsDir, withIntermediateDirectories: true)

        let scratchPath = ProcessInfo.processInfo.environment["PASTEIT_SCREENSHOT_SCRATCH"] ?? ""
        let scratchURL = URL(fileURLWithPath: scratchPath, isDirectory: true)
        let pasteItOG = try Data(contentsOf: scratchURL.appendingPathComponent("paste-it-og.png"))
        let githubOG = try Data(contentsOf: scratchURL.appendingPathComponent("github-og.png"))
        let resourceBundle = try locateResourceBundle(repoRoot: repoRoot)
        let originalBundle = L10n.bundle
        defer { L10n.bundle = originalBundle }

        let filterRaw = ProcessInfo.processInfo.environment["PASTEIT_SCREENSHOT_LOCALES"]
        let allowed = filterRaw.map { Set($0.split(separator: ",").map(String.init)) }

        var usedScreenCapture = 0
        var usedOffscreen = 0

        for spec in Self.specs {
            if let allowed, !allowed.contains(spec.lproj) { continue }

            let lprojURL = try #require(resourceBundle.url(forResource: spec.lproj, withExtension: "lproj"))
            let localizedBundle = try #require(Bundle(url: lprojURL))
            L10n.bundle = localizedBundle

            let suite = "PasteIt-ReadmeShot-\(spec.lproj)-\(UUID().uuidString)"
            let defaults = try #require(UserDefaults(suiteName: suite))
            defer { defaults.removePersistentDomain(forName: suite) }
            let settings = AppSettings(defaults: defaults)
            let tempRoot = FileManager.default.temporaryDirectory
                .appendingPathComponent("PasteItReadmeShot-\(spec.lproj)-\(UUID().uuidString)", isDirectory: true)
            let store = HistoryStore(ephemeralBlobRoot: tempRoot, settings: settings)
            defer { store.destroyEphemeralFiles() }
            let appState = AppState(
                settings: settings,
                historyStore: store,
                searchService: SearchService()
            )
            let pasteboard = NSPasteboard.withUniqueName()
            defer { pasteboard.releaseGlobally() }
            let pasteController = PasteController(blobStore: store.blobStore, pasteboard: pasteboard)

            // Seed 4 cards (reverse order because HistoryStore.add prepends).
            let card4Data = try renderCard4Image(
                line1: spec.imageLine1,
                line2: spec.imageLine2,
                line3: spec.imageLine3
            )
            let card4Ingested = try store.ingestImageData(card4Data)
            let githubIngested = try store.ingestImageData(githubOG)
            let pasteItIngested = try store.ingestImageData(pasteItOG)

            let clips: [CapturedClip] = [
                CapturedClip(
                    title: spec.imageLine1,
                    plainText: "",
                    htmlText: nil,
                    rtfData: nil,
                    primaryType: .image,
                    pasteboardTypes: ["public.png"],
                    sourceAppName: nil,
                    sourceBundleIdentifier: nil,
                    blobRelativePath: card4Ingested.blobRelativePath,
                    thumbnailRelativePath: card4Ingested.thumbnailRelativePath,
                    fileURLString: nil,
                    ocrText: "\(spec.imageLine1)\n\(spec.imageLine2)\n\(spec.imageLine3)",
                    linkTitle: nil,
                    linkIconRelativePath: nil,
                    linkImageRelativePath: nil,
                    imagePixelWidth: 1280,
                    imagePixelHeight: 800,
                    contentHash: DataHashing.sha256("card4-\(spec.lproj)"),
                    pendingOCRBlobRelativePath: nil
                ),
                CapturedClip(
                    title: "yipeng-git/paste-it",
                    plainText: "https://github.com/yipeng-git/paste-it",
                    htmlText: nil,
                    rtfData: nil,
                    primaryType: .url,
                    pasteboardTypes: ["public.url", "public.utf8-plain-text"],
                    sourceAppName: "Safari",
                    sourceBundleIdentifier: "com.apple.Safari",
                    blobRelativePath: nil,
                    thumbnailRelativePath: nil,
                    fileURLString: "https://github.com/yipeng-git/paste-it",
                    ocrText: nil,
                    linkTitle: "yipeng-git/paste-it",
                    linkIconRelativePath: githubIngested.blobRelativePath,
                    linkImageRelativePath: githubIngested.blobRelativePath,
                    imagePixelWidth: nil,
                    imagePixelHeight: nil,
                    contentHash: DataHashing.sha256("card3-\(spec.lproj)"),
                    pendingOCRBlobRelativePath: nil
                ),
                CapturedClip(
                    title: "Paste It",
                    plainText: spec.websiteURL,
                    htmlText: nil,
                    rtfData: nil,
                    primaryType: .url,
                    pasteboardTypes: ["public.url", "public.utf8-plain-text"],
                    sourceAppName: "Safari",
                    sourceBundleIdentifier: "com.apple.Safari",
                    blobRelativePath: nil,
                    thumbnailRelativePath: nil,
                    fileURLString: spec.websiteURL,
                    ocrText: nil,
                    linkTitle: "Paste It",
                    linkIconRelativePath: pasteItIngested.blobRelativePath,
                    linkImageRelativePath: pasteItIngested.blobRelativePath,
                    imagePixelWidth: nil,
                    imagePixelHeight: nil,
                    contentHash: DataHashing.sha256("card2-\(spec.lproj)"),
                    pendingOCRBlobRelativePath: nil
                ),
                CapturedClip(
                    title: spec.greeting,
                    plainText: spec.greeting,
                    htmlText: nil,
                    rtfData: nil,
                    primaryType: .text,
                    pasteboardTypes: ["public.utf8-plain-text"],
                    sourceAppName: spec.notesAppName,
                    sourceBundleIdentifier: "com.apple.Notes",
                    blobRelativePath: nil,
                    thumbnailRelativePath: nil,
                    fileURLString: nil,
                    ocrText: nil,
                    linkTitle: nil,
                    linkIconRelativePath: nil,
                    linkImageRelativePath: nil,
                    imagePixelWidth: nil,
                    imagePixelHeight: nil,
                    contentHash: DataHashing.sha256("card1-\(spec.lproj)"),
                    pendingOCRBlobRelativePath: nil
                ),
            ]
            for clip in clips {
                store.add(clip)
            }
            // Wait for search state & select the first card.
            await appState.awaitSearchResults()
            appState.selectFirst()

            let outputURL = screenshotsDir.appendingPathComponent(spec.filename)

            // Try real screen-region capture over a synthetic warm pastel backdrop panel first.
            let capturedCG: CGImage?
            if let screenCG = await tryScreenCapture(
                appState: appState,
                pasteController: pasteController,
                tempURL: tempRoot.appendingPathComponent("raw-\(spec.lproj).png")
            ) {
                capturedCG = screenCG
                usedScreenCapture += 1
            } else {
                capturedCG = try renderOffscreen(
                    appState: appState,
                    pasteController: pasteController
                )
                usedOffscreen += 1
            }

            let finalCG = try #require(capturedCG)
            let masked = try resizeAndMaskRounded(
                finalCG,
                width: Self.targetPixelWidth,
                height: Self.targetPixelHeight,
                cornerRadius: 48
            )
            try writePNG(masked, to: outputURL)
            print("Rendered \(spec.filename) (\(masked.width)×\(masked.height))")
        }

        print("Done: screenCapture=\(usedScreenCapture), offscreen=\(usedOffscreen)")
    }

    private func tryScreenCapture(
        appState: AppState,
        pasteController: PasteController,
        tempURL: URL
    ) async -> CGImage? {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return nil }
        let visible = screen.visibleFrame
        let width = Self.panelPointWidth
        let height = Self.panelPointHeight
        guard visible.width >= width && visible.height >= height else { return nil }

        // Position at the top edge so an idle cursor near screen center/bottom does not trigger card hover chrome.
        let frame = NSRect(
            x: visible.midX - width / 2,
            y: visible.maxY - height - 24,
            width: width,
            height: height
        )

        let backdrop = NSPanel(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        backdrop.isReleasedWhenClosed = false
        backdrop.level = .screenSaver
        backdrop.ignoresMouseEvents = true
        backdrop.hasShadow = false
        backdrop.hidesOnDeactivate = false
        backdrop.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        backdrop.appearance = NSAppearance(named: .aqua)
        backdrop.contentView = NSHostingView(rootView: warmBackdropView())
        backdrop.setFrame(frame, display: true)
        backdrop.orderFrontRegardless()

        let hosting = NSHostingController(
            rootView: TimelineView(appState: appState, pasteController: pasteController)
                .environment(\.colorScheme, .light)
        )
        let panel = NSPanel(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isReleasedWhenClosed = false
        panel.title = "Paste It (README)"
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isFloatingPanel = true
        panel.level = .screenSaver
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        panel.appearance = NSAppearance(named: .aqua)
        panel.contentViewController = hosting
        panel.isMovableByWindowBackground = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isOpaque = false
        panel.ignoresMouseEvents = true
        PanelCornerMask.apply(to: hosting.view)
        PanelCornerMask.apply(to: panel.contentView)
        panel.setFrame(frame, display: true)
        panel.order(.above, relativeTo: backdrop.windowNumber)

        defer {
            panel.orderOut(nil)
            panel.contentViewController = nil
            backdrop.orderOut(nil)
        }

        await Task.yield()
        // Wait for async blob image decoding so link cards always render full OG previews.
        try? await Task.sleep(nanoseconds: 450_000_000)
        await appState.awaitSearchResults()
        appState.selectFirst()
        try? await Task.sleep(nanoseconds: 450_000_000)

        do {
            try await ScreenRegionCapture.capture(frame, to: tempURL)
            guard let src = CGImageSourceCreateWithURL(tempURL as CFURL, nil),
                  let image = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
                return nil
            }
            // Reject blank/solid-transparent captures.
            if isMostlyBlank(image) { return nil }
            return image
        } catch {
            print("ScreenRegionCapture failed: \(error.localizedDescription); falling back to offscreen render")
            return nil
        }
    }

    private func renderOffscreen(
        appState: AppState,
        pasteController: PasteController
    ) throws -> CGImage {
        let size = NSSize(width: Self.panelPointWidth, height: Self.panelPointHeight)
        let root = ZStack {
            warmBackdropView()
            TimelineView(appState: appState, pasteController: pasteController)
        }
        .frame(width: size.width, height: size.height)
        .environment(\.colorScheme, .light)

        let host = NSHostingView(rootView: root)
        host.appearance = NSAppearance(named: .aqua)
        host.frame = NSRect(origin: .zero, size: size)
        host.layoutSubtreeIfNeeded()

        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Self.targetPixelWidth,
            pixelsHigh: Self.targetPixelHeight,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else {
            throw CocoaError(.coderInvalidValue)
        }
        rep.size = size
        host.cacheDisplay(in: host.bounds, to: rep)
        guard let cgImage = rep.cgImage else {
            throw CocoaError(.coderInvalidValue)
        }
        return cgImage
    }

    private func warmBackdropView() -> some View {
        ZStack {
            LinearGradient(
                stops: [
                    .init(color: Color(red: 0.99, green: 0.87, blue: 0.72), location: 0.0),
                    .init(color: Color(red: 0.99, green: 0.81, blue: 0.67), location: 0.35),
                    .init(color: Color(red: 0.96, green: 0.72, blue: 0.75), location: 0.72),
                    .init(color: Color(red: 0.97, green: 0.78, blue: 0.66), location: 1.0),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            RadialGradient(
                colors: [Color(red: 0.99, green: 0.91, blue: 0.69).opacity(0.85), .clear],
                center: UnitPoint(x: 0.12, y: 0.82),
                startRadius: 20,
                endRadius: 420
            )
            RadialGradient(
                colors: [Color(red: 0.93, green: 0.67, blue: 0.82).opacity(0.60), .clear],
                center: UnitPoint(x: 0.64, y: 0.85),
                startRadius: 20,
                endRadius: 420
            )
            RadialGradient(
                colors: [Color(red: 0.98, green: 0.84, blue: 0.61).opacity(0.75), .clear],
                center: UnitPoint(x: 0.95, y: 0.18),
                startRadius: 20,
                endRadius: 380
            )
        }
    }

    private func renderCard4Image(line1: String, line2: String, line3: String) throws -> Data {
        let width = 1280
        let height = 800
        let rep = try #require(
            NSBitmapImageRep(
                bitmapDataPlanes: nil,
                pixelsWide: width,
                pixelsHigh: height,
                bitsPerSample: 8,
                samplesPerPixel: 4,
                hasAlpha: true,
                isPlanar: false,
                colorSpaceName: .deviceRGB,
                bytesPerRow: 0,
                bitsPerPixel: 0
            )
        )
        rep.size = NSSize(width: width, height: height)

        let graphicsContext = try #require(NSGraphicsContext(bitmapImageRep: rep))
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = graphicsContext
        defer { NSGraphicsContext.restoreGraphicsState() }

        let bounds = NSRect(x: 0, y: 0, width: width, height: height)
        let bgGradient = try #require(
            NSGradient(
                starting: NSColor(red: 0.10, green: 0.15, blue: 0.25, alpha: 1.0),
                ending: NSColor(red: 0.22, green: 0.25, blue: 0.28, alpha: 1.0)
            )
        )
        bgGradient.draw(in: bounds, angle: -25)

        let cardRect = NSRect(x: 96, y: 150, width: width - 192, height: height - 300)
        let shadow = NSShadow()
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.32)
        shadow.shadowOffset = NSSize(width: 0, height: -14)
        shadow.shadowBlurRadius = 36
        NSGraphicsContext.saveGraphicsState()
        shadow.set()
        NSColor.white.setFill()
        NSBezierPath(roundedRect: cardRect, xRadius: 36, yRadius: 36).fill()
        NSGraphicsContext.restoreGraphicsState()

        let textX = cardRect.minX + 64
        let textWidth = cardRect.width - 128

        let titleFont = fittedFont(for: line1, maxSize: 58, minSize: 40, weight: .bold, maxWidth: textWidth)
        let bodySize = min(
            fittedFontSize(for: line2, maxSize: 36, minSize: 26, weight: .regular, maxWidth: textWidth),
            fittedFontSize(for: line3, maxSize: 36, minSize: 26, weight: .regular, maxWidth: textWidth)
        )
        let bodyFont = NSFont.systemFont(ofSize: bodySize, weight: .regular)
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: titleFont,
            .foregroundColor: NSColor(red: 0.08, green: 0.09, blue: 0.12, alpha: 1.0),
        ]
        let bodyAttrs: [NSAttributedString.Key: Any] = [
            .font: bodyFont,
            .foregroundColor: NSColor(red: 0.28, green: 0.32, blue: 0.39, alpha: 1.0),
        ]

        NSAttributedString(string: line1, attributes: titleAttrs)
            .draw(in: NSRect(x: textX, y: cardRect.maxY - 205, width: textWidth, height: 90))
        NSAttributedString(string: line2, attributes: bodyAttrs)
            .draw(in: NSRect(x: textX, y: cardRect.maxY - 280, width: textWidth, height: 70))
        NSAttributedString(string: line3, attributes: bodyAttrs)
            .draw(in: NSRect(x: textX, y: cardRect.maxY - 348, width: textWidth, height: 70))

        return try #require(rep.representation(using: .png, properties: [:]))
    }

    private func fittedFontSize(
        for text: String,
        maxSize: CGFloat,
        minSize: CGFloat,
        weight: NSFont.Weight,
        maxWidth: CGFloat
    ) -> CGFloat {
        var size = maxSize
        while size > minSize {
            let font = NSFont.systemFont(ofSize: size, weight: weight)
            let width = (text as NSString).size(withAttributes: [.font: font]).width
            if width <= maxWidth { return size }
            size -= 2
        }
        return minSize
    }

    private func fittedFont(
        for text: String,
        maxSize: CGFloat,
        minSize: CGFloat,
        weight: NSFont.Weight,
        maxWidth: CGFloat
    ) -> NSFont {
        NSFont.systemFont(
            ofSize: fittedFontSize(for: text, maxSize: maxSize, minSize: minSize, weight: weight, maxWidth: maxWidth),
            weight: weight
        )
    }

    private func resizeAndMaskRounded(
        _ source: CGImage,
        width: Int,
        height: Int,
        cornerRadius: CGFloat
    ) throws -> CGImage {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let ctx = try #require(
            CGContext(
                data: nil,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
        )
        ctx.interpolationQuality = .high
        let rect = CGRect(x: 0, y: 0, width: width, height: height)
        ctx.clear(rect)
        let path = CGPath(
            roundedRect: rect,
            cornerWidth: cornerRadius,
            cornerHeight: cornerRadius,
            transform: nil
        )
        ctx.addPath(path)
        ctx.clip()
        ctx.draw(source, in: rect)
        return try #require(ctx.makeImage())
    }

    private func writePNG(_ image: CGImage, to url: URL) throws {
        let dest = try #require(
            CGImageDestinationCreateWithURL(
                url as CFURL,
                UTType.png.identifier as CFString,
                1,
                nil
            )
        )
        CGImageDestinationAddImage(dest, image, nil)
        guard CGImageDestinationFinalize(dest) else {
            throw CocoaError(.fileWriteUnknown)
        }
    }

    private func isMostlyBlank(_ image: CGImage) -> Bool {
        let w = min(image.width, 32)
        let h = min(image.height, 16)
        guard let ctx = CGContext(
            data: nil,
            width: w,
            height: h,
            bitsPerComponent: 8,
            bytesPerRow: w * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return false }
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        guard let ptr = ctx.data?.assumingMemoryBound(to: UInt8.self) else { return false }
        var nonZero = 0
        let total = w * h
        for i in 0..<total {
            if ptr[i * 4 + 3] > 16 { nonZero += 1 }
        }
        return nonZero < total / 4
    }

    private func locateResourceBundle(repoRoot: URL) throws -> Bundle {
        let bundleName = ModuleResourceBundle.bundleName + ".bundle"
        var candidates: [URL] = []
        for loaded in Bundle.allBundles {
            candidates.append(loaded.bundleURL.deletingLastPathComponent().appendingPathComponent(bundleName, isDirectory: true))
            if let resourceURL = loaded.resourceURL {
                candidates.append(resourceURL.appendingPathComponent(bundleName, isDirectory: true))
            }
        }
        candidates.append(repoRoot.appendingPathComponent(".build/debug/\(bundleName)", isDirectory: true))
        candidates.append(repoRoot.appendingPathComponent(".build/arm64-apple-macosx/debug/\(bundleName)", isDirectory: true))
        if let resolved = ModuleResourceBundle.resolve(candidates: candidates, load: Bundle.init(url:)) {
            return resolved
        }
        throw CocoaError(.fileNoSuchFile, userInfo: [NSFilePathErrorKey: bundleName])
    }
}
