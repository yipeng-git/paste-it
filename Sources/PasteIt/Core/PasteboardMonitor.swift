import AppKit
import Foundation
import ImageIO
import PasteItCore
import UniformTypeIdentifiers

@MainActor
protocol PasteboardItemReading {
    var types: [String] { get }
    func string(forType rawType: String) -> String?
    func data(forType rawType: String) -> Data?
}

@MainActor
protocol PasteboardReading {
    var changeCount: Int { get }
    var topLevelTypes: [String] { get }
    func readItems() -> [any PasteboardItemReading]
    func readFileURLObjects() -> [URL]
    func readLegacyFilenames() -> [String]
}

@MainActor
struct SystemPasteboardItemReader: PasteboardItemReading {
    private let item: NSPasteboardItem

    init(item: NSPasteboardItem) {
        self.item = item
    }

    var types: [String] {
        item.types.map(\.rawValue)
    }

    func string(forType rawType: String) -> String? {
        item.string(forType: NSPasteboard.PasteboardType(rawType))
    }

    func data(forType rawType: String) -> Data? {
        item.data(forType: NSPasteboard.PasteboardType(rawType))
    }
}

@MainActor
struct SystemPasteboardReader: PasteboardReading {
    private let pasteboard: NSPasteboard

    init(pasteboard: NSPasteboard) {
        self.pasteboard = pasteboard
    }

    var changeCount: Int {
        pasteboard.changeCount
    }

    var topLevelTypes: [String] {
        pasteboard.types?.map(\.rawValue) ?? []
    }

    func readItems() -> [any PasteboardItemReading] {
        (pasteboard.pasteboardItems ?? []).map(SystemPasteboardItemReader.init(item:))
    }

    func readFileURLObjects() -> [URL] {
        let objects = pasteboard.readObjects(
            forClasses: [NSURL.self],
            options: [.urlReadingFileURLsOnly: true]
        ) as? [URL]
        return (objects ?? []).filter(\.isFileURL)
    }

    func readLegacyFilenames() -> [String] {
        let paths = pasteboard.propertyList(
            forType: NSPasteboard.PasteboardType("NSFilenamesPboardType")
        ) as? [String]
        return paths ?? []
    }
}

@MainActor
final class PasteboardMonitor: NSObject {
    struct FrontmostAppInfo: Sendable {
        let localizedName: String?
        let bundleIdentifier: String?
    }

    private enum ReadOutcome {
        case ready(PasteboardSnapshot)
        case ignored
        case unsupported
        case transientlyUnavailable
        case tornRead
    }

    private struct RetryState {
        let changeCount: Int
        var attempt: Int
        var task: Task<Void, Never>?
    }

    private static let defaultRetryDelaysNanoseconds: [UInt64] = [
        120_000_000,
        250_000_000,
        500_000_000,
        900_000_000,
        1_500_000_000
    ]

    private let reader: any PasteboardReading
    private let settings: AppSettings
    private let blobStore: BlobStore
    private let historyStore: HistoryStore
    private let pasteStackController: PasteStackController
    private let frontmostAppProvider: @MainActor () -> FrontmostAppInfo
    private let retryDelaysNanoseconds: [UInt64]

    private var timer: Timer?
    private var lastChangeCount: Int
    private var suppressedChangeCounts = Set<Int>()
    private var isCapturing = false
    private var retryState: RetryState?
    var onClipCaptured: (() -> Void)?

    convenience init(
        settings: AppSettings,
        blobStore: BlobStore,
        historyStore: HistoryStore,
        pasteStackController: PasteStackController,
        pasteboard: NSPasteboard = .general
    ) {
        self.init(
            reader: SystemPasteboardReader(pasteboard: pasteboard),
            settings: settings,
            blobStore: blobStore,
            historyStore: historyStore,
            pasteStackController: pasteStackController
        )
    }

    init(
        reader: any PasteboardReading,
        settings: AppSettings,
        blobStore: BlobStore,
        historyStore: HistoryStore,
        pasteStackController: PasteStackController,
        frontmostAppProvider: @escaping @MainActor () -> FrontmostAppInfo = {
            let app = NSWorkspace.shared.frontmostApplication
            return FrontmostAppInfo(
                localizedName: app?.localizedName,
                bundleIdentifier: app?.bundleIdentifier
            )
        },
        retryDelaysNanoseconds: [UInt64]? = nil
    ) {
        self.reader = reader
        self.settings = settings
        self.blobStore = blobStore
        self.historyStore = historyStore
        self.pasteStackController = pasteStackController
        self.frontmostAppProvider = frontmostAppProvider
        self.retryDelaysNanoseconds = retryDelaysNanoseconds ?? Self.defaultRetryDelaysNanoseconds
        self.lastChangeCount = reader.changeCount
    }

    func start() {
        stop()
        let interval = settings.clipboardCheckInterval
        // Block timer avoids @objc → @MainActor isolation checks that were crashing
        // (EXC_BAD_ACCESS in swift_task_isCurrentExecutor / objc_opt_class).
        let t = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.captureIfNeeded(trigger: .poll)
            }
        }
        t.tolerance = 0.1
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        cancelRetry()
    }

    func suppress(changeCount: Int) {
        suppressedChangeCounts.insert(changeCount)
        if retryState?.changeCount == changeCount {
            cancelRetry()
        }
        lastChangeCount = changeCount
    }

    /// Await any in-flight capture, then ingest a newer pasteboard change (or advance a pending retry)
    /// immediately. Called before ⇧⌘V so a copy-then-open doesn't wait for the poll or backoff timer.
    func flushPendingCapture() async {
        while isCapturing {
            try? await Task.sleep(nanoseconds: 8_000_000)
        }
        await captureIfNeeded(trigger: .flush)
    }

    private enum Trigger {
        case poll
        case retry(Int)
        case flush
    }

    private func cancelRetry() {
        retryState?.task?.cancel()
        retryState = nil
    }

    private func captureIfNeeded(trigger: Trigger) async {
        // Do not consume a newer changeCount while another snapshot is being normalized.
        guard !isCapturing else { return }

        var tornIterations = 0
        while tornIterations < 3 {
            let current = reader.changeCount

            if let activeRetry = retryState, activeRetry.changeCount != current {
                cancelRetry()
            }

            if case .retry(let expectedCount) = trigger, expectedCount != current {
                // Newer copy superseded this retry; fall through and evaluate `current` now.
            }

            guard current != lastChangeCount else { return }

            if suppressedChangeCounts.remove(current) != nil {
                cancelRetry()
                lastChangeCount = current
                return
            }

            if settings.capturePaused {
                cancelRetry()
                lastChangeCount = current
                return
            }

            // Let the scheduled backoff timer drive retry spacing unless explicitly flushed (e.g. ⇧⌘V).
            if case .poll = trigger,
               let activeRetry = retryState,
               activeRetry.changeCount == current,
               activeRetry.task != nil {
                return
            }

            if case .flush = trigger, retryState?.changeCount == current {
                retryState?.task?.cancel()
                retryState?.task = nil
            }

            switch snapshotPasteboard(expectedChangeCount: current) {
            case .ignored, .unsupported:
                cancelRetry()
                lastChangeCount = current
                return

            case .tornRead:
                tornIterations += 1
                continue

            case .transientlyUnavailable:
                scheduleRetryOrFinish(for: current)
                return

            case .ready(let snapshot):
                isCapturing = true
                let captured = await Self.normalize(
                    snapshot: snapshot,
                    blobStore: blobStore
                )
                isCapturing = false

                // Recheck suppression & pause state after async normalization off-main.
                if suppressedChangeCounts.remove(current) != nil || settings.capturePaused {
                    if let captured {
                        Self.cleanupDiscardedClipBlobs(captured, blobStore: blobStore)
                    }
                    if retryState?.changeCount == current {
                        cancelRetry()
                    }
                    if reader.changeCount == current || lastChangeCount < current {
                        lastChangeCount = max(lastChangeCount, current)
                    }
                    return
                }

                guard let captured else {
                    // Declared capturable types produced empty payload (e.g. deferred remote promise).
                    if reader.changeCount == current {
                        scheduleRetryOrFinish(for: current)
                    } else {
                        cancelRetry()
                    }
                    return
                }

                cancelRetry()
                if lastChangeCount < current || reader.changeCount == current {
                    lastChangeCount = current
                }
                historyStore.add(captured)
                onClipCaptured?()
                if captured.isRemoteClipboard {
                    pasteStackController.noteRemoteClipboardArrival(changeCount: current)
                } else if pasteStackController.isCollecting {
                    pasteStackController.append(captured)
                }

                // If another copy landed while normalization ran off-main, ingest it right away.
                if reader.changeCount != lastChangeCount {
                    tornIterations += 1
                    continue
                }
                return
            }
        }
    }

    private func scheduleRetryOrFinish(for changeCount: Int) {
        let nextAttempt: Int
        if let existing = retryState, existing.changeCount == changeCount {
            existing.task?.cancel()
            nextAttempt = existing.attempt + 1
        } else {
            cancelRetry()
            nextAttempt = 0
        }

        guard nextAttempt < retryDelaysNanoseconds.count else {
            cancelRetry()
            lastChangeCount = changeCount
            return
        }

        let delay = retryDelaysNanoseconds[nextAttempt]
        var state = RetryState(changeCount: changeCount, attempt: nextAttempt, task: nil)
        state.task = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: delay)
            guard !Task.isCancelled else { return }
            await self?.captureIfNeeded(trigger: .retry(changeCount))
        }
        retryState = state
    }

    /// Lightweight pasteboard read — stays on the main actor and only queries declared types.
    private func snapshotPasteboard(expectedChangeCount: Int) -> ReadOutcome {
        let sourceApp = frontmostAppProvider()
        // Never bypass ignored frontmost apps based on untrusted pasteboard markers.
        guard !settings.isIgnored(bundleIdentifier: sourceApp.bundleIdentifier) else {
            return .ignored
        }

        let topTypes = reader.topLevelTypes
        if topTypes.contains(where: settings.ignoresPasteboardType) {
            return .ignored
        }

        let pasteboardItems = reader.readItems()
        guard reader.changeCount == expectedChangeCount else {
            return .tornRead
        }
        guard !pasteboardItems.isEmpty else {
            return .transientlyUnavailable
        }

        let itemTypes = pasteboardItems.flatMap(\.types)
        let allTypesSet = Set(topTypes).union(itemTypes)
        guard !allTypesSet.contains(where: settings.ignoresPasteboardType) else {
            return .ignored
        }

        let types = Array(allTypesSet).sorted()
        guard UniversalClipboardSupport.declaresPotentiallyCapturableType(types) else {
            return .unsupported
        }

        let isRemote = UniversalClipboardSupport.isRemoteClipboard(types: types)
        if isRemote {
            pasteStackController.noteRemoteClipboardArrival(changeCount: expectedChangeCount)
        }

        let declaresFileURL = allTypesSet.contains("public.file-url")
            || allTypesSet.contains("NSFilenamesPboardType")
            || allTypesSet.contains(where: { UTType($0)?.conforms(to: .fileURL) == true })
        let fileURLs = declaresFileURL
            ? Self.collectFileURLs(from: reader, items: pasteboardItems)
            : []

        let declaresWebURL = allTypesSet.contains("public.url")
            || allTypesSet.contains("Apple URL pasteboard type")
        let url: URL? = declaresWebURL
            ? Self.firstString(in: pasteboardItems, forTypes: ["public.url", "Apple URL pasteboard type"])
                .flatMap(URL.init(string:))
                .flatMap { ClipTypeResolver.isWebURL($0) ? $0 : nil }
            : nil

        let declaresString = allTypesSet.contains(NSPasteboard.PasteboardType.string.rawValue)
            || allTypesSet.contains("public.plain-text")
            || allTypesSet.contains("NSStringPboardType")
        let explicitPlainText = declaresString
            ? Self.firstString(
                in: pasteboardItems,
                forTypes: [
                    NSPasteboard.PasteboardType.string.rawValue,
                    "public.plain-text",
                    "NSStringPboardType"
                ]
            )
            : nil

        let declaresHTML = allTypesSet.contains(NSPasteboard.PasteboardType.html.rawValue)
            || allTypesSet.contains("Apple HTML pasteboard type")
        let html = declaresHTML
            ? Self.firstString(
                in: pasteboardItems,
                forTypes: [NSPasteboard.PasteboardType.html.rawValue, "Apple HTML pasteboard type"]
            )
            : nil

        let declaresRTF = allTypesSet.contains(NSPasteboard.PasteboardType.rtf.rawValue)
            || allTypesSet.contains("NeXT Rich Text Format v1.0 pasteboard type")
        let rtf = declaresRTF
            ? Self.firstData(
                in: pasteboardItems,
                forTypes: [
                    NSPasteboard.PasteboardType.rtf.rawValue,
                    "NeXT Rich Text Format v1.0 pasteboard type"
                ]
            )
            : nil

        let declaresRTFD = allTypesSet.contains(NSPasteboard.PasteboardType.rtfd.rawValue)
            || allTypesSet.contains("com.apple.flat-rtfd")
            || allTypesSet.contains("NeXT RTFD pasteboard type")
        let rtfd = (rtf == nil && declaresRTFD)
            ? Self.firstData(
                in: pasteboardItems,
                forTypes: [
                    NSPasteboard.PasteboardType.rtfd.rawValue,
                    "com.apple.flat-rtfd",
                    "NeXT RTFD pasteboard type"
                ]
            )
            : nil

        // For local Finder file copies, skip inline TIFF/PNG file-icon previews (`fileURLs.isEmpty`).
        // For Universal Clipboard / `shared-pasteboard` transfers, read inline image formats
        // (`public.png`, `public.jpeg`, `public.heic`, etc.), skipping TIFF-only icon previews on non-image documents.
        let hasTransientRemoteFiles = !fileURLs.isEmpty
            && (isRemote || fileURLs.allSatisfy(UniversalClipboardSupport.isTransientSharedPasteboardFileURL))
        let shouldInspectInlineImage = fileURLs.isEmpty || hasTransientRemoteFiles

        var imageData: Data?
        var imageExtension = "png"
        if shouldInspectInlineImage {
            let candidates = UniversalClipboardSupport.candidateImageTypes(from: types)
            let nonImageStagedDocument = hasTransientRemoteFiles && fileURLs.contains { url in
                let ext = url.pathExtension.lowercased()
                guard !ext.isEmpty, let ut = UTType(filenameExtension: ext) else { return false }
                return !ut.conforms(to: .image)
            }
            for candidate in candidates {
                if nonImageStagedDocument && candidate.type == NSPasteboard.PasteboardType.tiff.rawValue {
                    continue
                }
                if let data = Self.firstData(in: pasteboardItems, forTypes: [candidate.type]),
                   !data.isEmpty {
                    imageData = data
                    imageExtension = candidate.fileExtension
                    break
                }
            }
        }

        // Recheck changeCount after reading data to prevent torn snapshots across two consecutive copies.
        guard reader.changeCount == expectedChangeCount else {
            return .tornRead
        }

        let resolvedSourceName: String?
        let resolvedSourceBundleID: String?
        if isRemote {
            resolvedSourceName = L10n.tr("source.otherDevice", default: "From Another Device")
            resolvedSourceBundleID = UniversalClipboardSupport.remoteSourceIdentifier
        } else {
            resolvedSourceName = sourceApp.localizedName
            resolvedSourceBundleID = sourceApp.bundleIdentifier
        }

        return .ready(
            PasteboardSnapshot(
                itemCount: pasteboardItems.count,
                types: types,
                isRemoteClipboard: isRemote,
                fileURLs: fileURLs,
                url: url,
                explicitPlainText: explicitPlainText,
                html: html,
                rtf: rtf,
                rtfd: rtfd,
                imageData: imageData,
                imageExtension: imageExtension,
                sourceAppName: resolvedSourceName,
                sourceBundleIdentifier: resolvedSourceBundleID
            )
        )
    }

    private static func firstString(
        in items: [any PasteboardItemReading],
        forTypes rawTypes: [String]
    ) -> String? {
        for item in items {
            let itemTypes = Set(item.types)
            for rawType in rawTypes where itemTypes.contains(rawType) {
                if let value = item.string(forType: rawType), !value.isEmpty {
                    return value
                }
            }
        }
        return nil
    }

    private static func firstData(
        in items: [any PasteboardItemReading],
        forTypes rawTypes: [String]
    ) -> Data? {
        for item in items {
            let itemTypes = Set(item.types)
            for rawType in rawTypes where itemTypes.contains(rawType) {
                if let data = item.data(forType: rawType), !data.isEmpty {
                    return data
                }
            }
        }
        return nil
    }

    private static func collectFileURLs(
        from reader: any PasteboardReading,
        items: [any PasteboardItemReading]
    ) -> [URL] {
        var urls: [URL] = []

        urls.append(contentsOf: reader.readFileURLObjects())

        for item in items where item.types.contains(NSPasteboard.PasteboardType.fileURL.rawValue) {
            if let string = item.string(forType: NSPasteboard.PasteboardType.fileURL.rawValue),
               let url = URL(string: string),
               url.isFileURL {
                urls.append(url)
            }
        }

        if reader.topLevelTypes.contains("NSFilenamesPboardType") {
            urls.append(contentsOf: reader.readLegacyFilenames().map { URL(fileURLWithPath: $0) })
        }

        var seen = Set<String>()
        return urls.filter { seen.insert($0.absoluteString).inserted }
    }

    /// Blob write / thumbnail / hash — safe to run off the main actor.
    private nonisolated static func normalize(
        snapshot: PasteboardSnapshot,
        blobStore: BlobStore
    ) async -> CapturedClip? {
        var fileURLs = snapshot.fileURLs
        let url = snapshot.url
        var explicitPlainText = snapshot.explicitPlainText
        let html = snapshot.html
        var rtf = snapshot.rtf
        var imageData = snapshot.imageData
        var imageExtension = snapshot.imageExtension

        // Unpack flat-RTFD (`com.apple.flat-rtfd`) commonly sent by iOS Notes / Safari / Mail via Handoff.
        if rtf == nil, let rtfdData = snapshot.rtfd, !rtfdData.isEmpty {
            let extracted = await MainActor.run {
                RichPlainText.extractFromRTFD(rtfdData)
            }
            if let extracted {
                if let convertedRTF = extracted.rtfData, !convertedRTF.isEmpty {
                    rtf = convertedRTF
                }
                if (explicitPlainText?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true),
                   !extracted.plainText.isEmpty {
                    explicitPlainText = extracted.plainText
                }
            }
        }

        // 1. Strip transient Universal Clipboard file-URL wrappers when inline content is already present.
        let unwrapped = UniversalClipboardSupport.unwrapRemoteWrapperFiles(
            fileURLs: fileURLs,
            isRemoteClipboard: snapshot.isRemoteClipboard,
            explicitPlainText: explicitPlainText,
            hasWebURL: url != nil,
            hasHTML: html?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
            hasRTF: rtf?.isEmpty == false,
            hasInlineImage: imageData != nil
        )
        fileURLs = unwrapped.effectiveFileURLs
        if !unwrapped.strippedWrapperFileURLs.isEmpty && unwrapped.plainTextWasWrapperPath {
            explicitPlainText = nil
        }

        // 2. Inspect remaining Universal Clipboard / `shared-pasteboard` staged files:
        //    - unwrap `.rtfd` / `.rtf` text bundles (iTerm2 #10579),
        //    - unwrap staged image files (`IMG_xxxx.jpeg`, `.heic`, extensionless image blobs),
        //    - persist genuine iOS Files.app documents into `BlobStore` before `useractivityd` deletes them.
        var stagedDocumentBlobPath: String?
        var stagedFileFingerprints: [String] = []
        let hasRemoteOrTransientFiles = !fileURLs.isEmpty
            && (snapshot.isRemoteClipboard || fileURLs.allSatisfy(UniversalClipboardSupport.isTransientSharedPasteboardFileURL))

        if hasRemoteOrTransientFiles {
            if fileURLs.count == 1 {
                let stagedURL = fileURLs[0]
                let ext = stagedURL.pathExtension.lowercased()
                if (ext == "rtfd" || ext == "rtf"),
                   UniversalClipboardSupport.isTransientSharedPasteboardFileURL(stagedURL) {
                    let extracted = await MainActor.run {
                        RichPlainText.extractFromRichTextURL(stagedURL)
                    }
                    if let extracted {
                        fileURLs = []
                        if !extracted.plainText.isEmpty {
                            explicitPlainText = extracted.plainText
                        }
                        if rtf == nil, let extractedRTF = extracted.rtfData, !extractedRTF.isEmpty {
                            rtf = extractedRTF
                        }
                    }
                } else if imageData == nil,
                          let loadedImage = extractStagedImageIfApplicable(from: stagedURL) {
                    imageData = loadedImage.data
                    imageExtension = loadedImage.fileExtension
                    fileURLs = []
                    if unwrapped.plainTextWasWrapperPath {
                        explicitPlainText = nil
                    }
                }
            }

            // Genuine remote file(s): copy out of `shared-pasteboard` into `BlobStore` so later paste works.
            if !fileURLs.isEmpty {
                var persistedURLs: [URL] = []
                var createdContainers: [URL] = []
                var firstRelativePath: String?
                var allSucceeded = true

                for fileURL in fileURLs {
                    if UniversalClipboardSupport.isTransientSharedPasteboardFileURL(fileURL) {
                        let cleanName = UniversalClipboardSupport.sanitizeStagedFileName(
                            fileURL.lastPathComponent,
                            fallbackExtension: fileURL.pathExtension
                        )
                        switch blobStore.storeStagedFileOutcome(
                            from: fileURL,
                            sanitizedFileName: cleanName
                        ) {
                        case .copied(let relativePath, let storedURL, let containerURL, let contentSHA256):
                            createdContainers.append(containerURL)
                            persistedURLs.append(storedURL)
                            stagedFileFingerprints.append("\(cleanName):\(contentSHA256)")
                            if firstRelativePath == nil {
                                firstRelativePath = relativePath
                            }
                        case .skippedNonRegularOrOversize:
                            persistedURLs.append(fileURL)
                            stagedFileFingerprints.append(fileURL.absoluteString)
                        case .incompleteOrMissing:
                            // Staged file not yet materialized or still 0 bytes on disk — allow bounded retry.
                            allSucceeded = false
                        }
                        if !allSucceeded {
                            break
                        }
                    } else {
                        persistedURLs.append(fileURL)
                        stagedFileFingerprints.append(fileURL.absoluteString)
                    }
                }

                if !allSucceeded {
                    for containerURL in createdContainers {
                        try? FileManager.default.removeItem(at: containerURL)
                    }
                    return nil
                }

                fileURLs = persistedURLs
                if persistedURLs.count == 1 {
                    stagedDocumentBlobPath = firstRelativePath
                }
                if unwrapped.plainTextWasWrapperPath {
                    explicitPlainText = persistedURLs.first?.lastPathComponent
                }
            }
        }

        var plainText = explicitPlainText
            ?? (imageData == nil ? fileURLs.first?.path : nil)
            ?? url?.absoluteString
            ?? ""

        // Some apps put content only in HTML/RTF (empty or whitespace plain text).
        // Derive a real plain string so title / cards / search match Space preview & edit.
        if plainText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           html != nil || rtf != nil {
            let currentRTF = rtf
            let derived = await MainActor.run {
                RichPlainText.extract(htmlText: html, rtfData: currentRTF)
            }
            if !derived.isEmpty {
                plainText = derived
            }
        }

        // Validate inline image bytes with ImageIO so corrupt or zero-frame promises are retried cleanly.
        if let candidateImage = imageData, fileURLs.isEmpty {
            if let source = CGImageSourceCreateWithData(candidateImage as CFData, nil),
               CGImageSourceGetCount(source) > 0 {
                let uti = CGImageSourceGetType(source) as String?
                imageExtension = UniversalClipboardSupport.imageFormat(
                    utTypeIdentifier: uti,
                    pathExtension: imageExtension
                ).fileExtension
            } else {
                imageData = nil
            }
        }

        let resolved = ClipTypeResolver.resolve(
            .init(
                fileURLs: fileURLs,
                webURL: url,
                plainText: plainText,
                hasHTML: html?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
                hasRTF: rtf?.isEmpty == false,
                hasImageData: imageData != nil
            )
        )
        let primaryType = ClipType(rawValue: resolved.primaryTypeRaw) ?? .text

        guard hasCapturableContent(
            plainText: plainText,
            html: html,
            rtf: rtf,
            fileURLs: fileURLs,
            url: url,
            hasImage: imageData != nil
        ) else {
            return nil
        }

        var blobPath: String? = stagedDocumentBlobPath
        var thumbnailPath: String?
        var imagePixelWidth: Int?
        var imagePixelHeight: Int?
        var pendingOCRBlobRelativePath: String?

        // File copies may include a TIFF preview — never promote them to Image.
        if let imageData, fileURLs.isEmpty {
            let imageID = UUID()
            blobPath = try? blobStore.store(
                data: imageData,
                preferredExtension: imageExtension,
                id: imageID
            )
            if let thumb = try? blobStore.storeThumbnail(fromImageData: imageData, id: imageID) {
                thumbnailPath = thumb.path
                if thumb.pixelWidth > 0, thumb.pixelHeight > 0 {
                    imagePixelWidth = thumb.pixelWidth
                    imagePixelHeight = thumb.pixelHeight
                }
            }
            pendingOCRBlobRelativePath = blobPath
        }

        let title = makeTitle(
            primaryType: primaryType,
            plainText: plainText,
            fileURLs: fileURLs,
            webURL: url,
            isDirectory: resolved.isDirectory
        )

        let hashSeed: Data
        if let imageData, fileURLs.isEmpty {
            hashSeed = imageData
        } else if !fileURLs.isEmpty {
            if !stagedFileFingerprints.isEmpty {
                hashSeed = Data(
                    (["staged-file"] + stagedFileFingerprints).joined(separator: "\n").utf8
                )
            } else {
                hashSeed = Data(
                    (["file"] + resolved.fileURLStrings).joined(separator: "\n").utf8
                )
            }
        } else if let rtf {
            hashSeed = rtf
        } else {
            hashSeed = Data(
                [
                    primaryType.rawValue,
                    plainText,
                    html ?? "",
                    url?.absoluteString ?? ""
                ]
                .joined(separator: "\n")
                .utf8
            )
        }

        let fileURLString: String? = {
            if !resolved.fileURLStrings.isEmpty {
                return resolved.fileURLStrings.joined(separator: "\n")
            }
            if primaryType == .url {
                return url?.absoluteString ?? plainText.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            return nil
        }()

        return CapturedClip(
            title: title,
            plainText: plainText,
            htmlText: html,
            rtfData: rtf,
            primaryType: primaryType,
            pasteboardTypes: snapshot.types,
            sourceAppName: snapshot.sourceAppName,
            sourceBundleIdentifier: snapshot.sourceBundleIdentifier,
            blobRelativePath: blobPath,
            thumbnailRelativePath: thumbnailPath,
            fileURLString: fileURLString,
            ocrText: nil,
            linkTitle: nil,
            linkIconRelativePath: nil,
            linkImageRelativePath: nil,
            imagePixelWidth: imagePixelWidth,
            imagePixelHeight: imagePixelHeight,
            contentHash: DataHashing.sha256(hashSeed),
            pendingOCRBlobRelativePath: pendingOCRBlobRelativePath,
            isRemoteClipboard: snapshot.isRemoteClipboard
        )
    }

    private nonisolated static func extractStagedImageIfApplicable(
        from fileURL: URL,
        maxBytes: Int64 = 64 * 1024 * 1024
    ) -> (data: Data, fileExtension: String)? {
        guard fileURL.isFileURL else { return nil }
        guard let values = try? fileURL.resourceValues(
            forKeys: [.isRegularFileKey, .isDirectoryKey, .isSymbolicLinkKey, .fileSizeKey]
        ),
        values.isRegularFile == true,
        values.isDirectory != true,
        values.isSymbolicLink != true else {
            return nil
        }
        let size = Int64(values.fileSize ?? 0)
        guard size > 0, size <= maxBytes else { return nil }

        // Exclude PDF documents so a copied PDF in iOS Files.app remains a `.file` document.
        if fileURL.pathExtension.lowercased() == "pdf" {
            return nil
        }

        guard let source = CGImageSourceCreateWithURL(fileURL as CFURL, nil),
              CGImageSourceGetCount(source) > 0,
              let uti = CGImageSourceGetType(source) as String?,
              let utType = UTType(uti),
              utType.conforms(to: .image),
              !utType.conforms(to: .pdf) else {
            return nil
        }

        guard let data = try? Data(contentsOf: fileURL), !data.isEmpty else {
            return nil
        }
        let format = UniversalClipboardSupport.imageFormat(
            utTypeIdentifier: uti,
            pathExtension: fileURL.pathExtension
        )
        return (data, format.fileExtension)
    }

    private nonisolated static func cleanupDiscardedClipBlobs(
        _ clip: CapturedClip,
        blobStore: BlobStore
    ) {
        let model = clip.makeModel()
        let paths = model.attachmentPaths
        if !paths.isEmpty {
            blobStore.removeFiles(for: paths)
        }
    }

    private nonisolated static func hasCapturableContent(
        plainText: String,
        html: String?,
        rtf: Data?,
        fileURLs: [URL],
        url: URL?,
        hasImage: Bool
    ) -> Bool {
        if hasImage || !fileURLs.isEmpty || url != nil { return true }
        if rtf?.isEmpty == false { return true }
        if html?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false { return true }
        return !plainText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private nonisolated static func makeTitle(
        primaryType: ClipType,
        plainText: String,
        fileURLs: [URL],
        webURL: URL?,
        isDirectory: Bool
    ) -> String {
        if fileURLs.count > 1 {
            return "\(fileURLs.count) copied items"
        }
        if let fileURL = fileURLs.first {
            let name = fileURL.lastPathComponent
            if name.isEmpty {
                return fileURL.absoluteString
            }
            if isDirectory, !name.hasSuffix("/") {
                return name
            }
            return name
        }
        if let webURL {
            return webURL.absoluteString
        }
        let trimmed = plainText
            .replacingOccurrences(of: "\n", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            return String(trimmed.prefix(80))
        }
        return primaryType.title
    }
}

/// Immutable pasteboard snapshot that can leave the main actor.
private struct PasteboardSnapshot: Sendable {
    let itemCount: Int
    let types: [String]
    let isRemoteClipboard: Bool
    let fileURLs: [URL]
    let url: URL?
    let explicitPlainText: String?
    let html: String?
    let rtf: Data?
    let rtfd: Data?
    let imageData: Data?
    let imageExtension: String
    let sourceAppName: String?
    let sourceBundleIdentifier: String?
}
