import AppKit
import CoreGraphics
import Foundation
import ImageIO
import SwiftData
import SwiftUI
import Testing
import UniformTypeIdentifiers
import PasteItCore
@testable import PasteIt

@MainActor
@Suite("Universal Clipboard & Continuity integration", .serialized)
struct UniversalClipboardIntegrationTests {
    @MainActor
    private final class MockPasteboardItem: PasteboardItemReading {
        let types: [String]
        private let stringHandler: (String) -> String?
        private let dataHandler: (String) -> Data?

        init(
            types: [String],
            strings: [String: String] = [:],
            data: [String: Data] = [:],
            onReadString: ((String) -> String?)? = nil,
            onReadData: ((String) -> Data?)? = nil
        ) {
            self.types = types
            self.stringHandler = onReadString ?? { strings[$0] }
            self.dataHandler = onReadData ?? { data[$0] }
        }

        func string(forType rawType: String) -> String? {
            stringHandler(rawType)
        }

        func data(forType rawType: String) -> Data? {
            dataHandler(rawType)
        }
    }

    @MainActor
    private final class MockPasteboardReader: PasteboardReading {
        var changeCount: Int = 0
        var topLevelTypes: [String] = []
        var itemsProvider: () -> [any PasteboardItemReading] = { [] }
        var fileURLsProvider: () -> [URL] = { [] }
        var legacyFilenamesProvider: () -> [String] = { [] }

        func readItems() -> [any PasteboardItemReading] {
            itemsProvider()
        }

        func readFileURLObjects() -> [URL] {
            fileURLsProvider()
        }

        func readLegacyFilenames() -> [String] {
            legacyFilenamesProvider()
        }
    }

    @MainActor
    private final class Fixture {
        let suite = "PasteIt-UniversalClipboard-Tests-\(UUID().uuidString)"
        let defaults: UserDefaults
        let settings: AppSettings
        let root: URL
        let store: HistoryStore
        let pasteboard = NSPasteboard.withUniqueName()
        let paste: PasteController
        let stack: PasteStackController
        var frontmostApp = PasteboardMonitor.FrontmostAppInfo(
            localizedName: "Safari",
            bundleIdentifier: "com.apple.Safari"
        )

        init() {
            defaults = UserDefaults(suiteName: suite)!
            settings = AppSettings(defaults: defaults)
            root = FileManager.default.temporaryDirectory
                .appendingPathComponent("PasteItEphemeral-UC-\(UUID().uuidString)", isDirectory: true)
            store = HistoryStore(ephemeralBlobRoot: root, settings: settings)
            paste = PasteController(blobStore: store.blobStore, pasteboard: pasteboard)
            stack = PasteStackController(pasteController: paste, settings: settings, pasteboard: pasteboard)
        }

        func makeSystemMonitor(
            retryDelays: [UInt64] = [10_000_000, 20_000_000, 30_000_000]
        ) -> PasteboardMonitor {
            PasteboardMonitor(
                reader: SystemPasteboardReader(pasteboard: pasteboard),
                settings: settings,
                blobStore: store.blobStore,
                historyStore: store,
                pasteStackController: stack,
                frontmostAppProvider: { [unowned self] in self.frontmostApp },
                retryDelaysNanoseconds: retryDelays
            )
        }

        func makeMockMonitor(
            reader: MockPasteboardReader,
            retryDelays: [UInt64] = [12_000_000, 20_000_000, 30_000_000]
        ) -> PasteboardMonitor {
            PasteboardMonitor(
                reader: reader,
                settings: settings,
                blobStore: store.blobStore,
                historyStore: store,
                pasteStackController: stack,
                frontmostAppProvider: { [unowned self] in self.frontmostApp },
                retryDelaysNanoseconds: retryDelays
            )
        }

        func close() {
            stack.close()
            store.discardRemovalUndo()
            store.destroyEphemeralFiles()
            defaults.removePersistentDomain(forName: suite)
            pasteboard.releaseGlobally()
        }
    }

    private static func makeSyntheticImageData(utType: UTType, width: Int = 8, height: Int = 8) throws -> Data {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let context = try #require(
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
        context.setFillColor(red: 0.2, green: 0.55, blue: 0.92, alpha: 1.0)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let cgImage = try #require(context.makeImage())

        let out = NSMutableData()
        let dest = try #require(
            CGImageDestinationCreateWithData(out as CFMutableData, utType.identifier as CFString, 1, nil)
        )
        CGImageDestinationAddImage(dest, cgImage, nil)
        #expect(CGImageDestinationFinalize(dest))
        return out as Data
    }

    @Test
    func deferredRemotePromiseRetriesSameChangeCountAndAttributesToRemoteDevice() async throws {
        let f = Fixture()
        defer { f.close() }

        let reader = MockPasteboardReader()
        let monitor = f.makeMockMonitor(reader: reader, retryDelays: [15_000_000, 25_000_000, 40_000_000])
        defer { monitor.stop() }

        var itemReads = 0
        reader.changeCount = 1
        reader.topLevelTypes = [
            UniversalClipboardSupport.remoteClipboardPasteboardType,
            NSPasteboard.PasteboardType.string.rawValue
        ]
        reader.itemsProvider = {
            itemReads += 1
            // Simulate BLE promise registered at changeCount=1 while AWDL payload arrives 2 ticks later.
            if itemReads == 1 {
                return []
            }
            if itemReads == 2 {
                return [
                    MockPasteboardItem(
                        types: [
                            UniversalClipboardSupport.remoteClipboardPasteboardType,
                            NSPasteboard.PasteboardType.string.rawValue
                        ],
                        strings: [:]
                    )
                ]
            }
            return [
                MockPasteboardItem(
                    types: [
                        UniversalClipboardSupport.remoteClipboardPasteboardType,
                        NSPasteboard.PasteboardType.string.rawValue
                    ],
                    strings: [NSPasteboard.PasteboardType.string.rawValue: "Synthetic Handoff OTP 482910"]
                )
            ]
        }

        await monitor.flushPendingCapture()
        #expect(f.store.clips.isEmpty)

        // Wait for bounded retry backoff to resolve changeCount == 1 without advancing changeCount.
        // Use a deadline loop so parallel @MainActor UI layout tests cannot starve a fixed sleep.
        let deadline = ContinuousClock.now + .seconds(3)
        while f.store.clips.isEmpty && ContinuousClock.now < deadline {
            try await Task.sleep(nanoseconds: 15_000_000)
        }

        let captured = try #require(f.store.clips.first)
        #expect(itemReads == 3)
        #expect(captured.plainText == "Synthetic Handoff OTP 482910")
        #expect(captured.sourceBundleIdentifier == UniversalClipboardSupport.remoteSourceIdentifier)
        #expect(captured.sourceAppName != "Safari")
        #expect(ClipVisualCache.shared.sourceIcon(for: captured) != nil)

        // Verify a permanently empty promise stops retrying after the configured retry cap (1 initial + 3 retries = 4).
        var exhaustedReads = 0
        reader.changeCount = 2
        reader.itemsProvider = {
            exhaustedReads += 1
            return []
        }
        await monitor.flushPendingCapture()
        let exhaustDeadline = ContinuousClock.now + .seconds(3)
        while exhaustedReads < 4 && ContinuousClock.now < exhaustDeadline {
            try await Task.sleep(nanoseconds: 15_000_000)
        }
        try await Task.sleep(nanoseconds: 80_000_000)
        #expect(exhaustedReads == 4)
    }

    @Test
    func disabledUniversalClipboardOrIgnoredFrontmostAppNeverFetchesRemoteBytes() async {
        let f = Fixture()
        defer { f.close() }

        let reader = MockPasteboardReader()
        let monitor = f.makeMockMonitor(reader: reader)
        defer { monitor.stop() }

        var payloadReads = 0
        let remoteItem = MockPasteboardItem(
            types: [
                UniversalClipboardSupport.remoteClipboardPasteboardType,
                NSPasteboard.PasteboardType.string.rawValue
            ],
            onReadString: { _ in
                payloadReads += 1
                return "Should never be pulled over AWDL"
            }
        )

        // 1. User turned off Universal Clipboard capture in Settings.
        f.settings.captureUniversalClipboard = false
        reader.changeCount = 1
        reader.topLevelTypes = remoteItem.types
        reader.itemsProvider = { [remoteItem] }
        await monitor.flushPendingCapture()
        #expect(payloadReads == 0)
        #expect(f.store.clips.isEmpty)

        // 2. Re-enabled, but an ignored password manager is frontmost on the Mac:
        //    must not bypass ignored-app rules based on an untrusted pasteboard marker.
        f.settings.captureUniversalClipboard = true
        f.frontmostApp = .init(localizedName: "1Password", bundleIdentifier: "com.1password.1password")
        reader.changeCount = 2
        await monitor.flushPendingCapture()
        #expect(payloadReads == 0)
        #expect(f.store.clips.isEmpty)

        // 3. Normal frontmost app + concealed marker on remote item: skipped without pulling bytes.
        f.frontmostApp = .init(localizedName: "Notes", bundleIdentifier: "com.apple.Notes")
        let concealedRemote = MockPasteboardItem(
            types: [
                UniversalClipboardSupport.remoteClipboardPasteboardType,
                "org.nspasteboard.ConcealedType",
                NSPasteboard.PasteboardType.string.rawValue
            ],
            onReadString: { _ in
                payloadReads += 1
                return "Concealed secret"
            }
        )
        reader.changeCount = 3
        reader.topLevelTypes = concealedRemote.types
        reader.itemsProvider = { [concealedRemote] }
        await monitor.flushPendingCapture()
        #expect(payloadReads == 0)
        #expect(f.store.clips.isEmpty)
    }

    @Test
    func tornPasteboardChangeDuringReadDiscardsMixedSnapshotAndCapturesNewest() async throws {
        let f = Fixture()
        defer { f.close() }

        let reader = MockPasteboardReader()
        let monitor = f.makeMockMonitor(reader: reader)
        defer { monitor.stop() }

        reader.changeCount = 1
        reader.topLevelTypes = [NSPasteboard.PasteboardType.string.rawValue]
        reader.itemsProvider = {
            if reader.changeCount == 1 {
                return [
                    MockPasteboardItem(
                        types: [NSPasteboard.PasteboardType.string.rawValue],
                        onReadString: { _ in
                            // Another copy lands while reading copy #1.
                            reader.changeCount = 2
                            return "Stale partial copy #1"
                        }
                    )
                ]
            }
            return [
                MockPasteboardItem(
                    types: [NSPasteboard.PasteboardType.string.rawValue],
                    strings: [NSPasteboard.PasteboardType.string.rawValue: "Consistent copy #2"]
                )
            ]
        }

        await monitor.flushPendingCapture()
        #expect(f.store.clips.count == 1)
        #expect(f.store.clips.first?.plainText == "Consistent copy #2")
    }

    @Test
    func remoteTextAndRTFDUnwrapTransientSharedPasteboardFileURLs() async throws {
        let f = Fixture()
        defer { f.close() }
        let monitor = f.makeSystemMonitor()
        defer { monitor.stop() }

        let fakeSharedDir = f.root
            .appendingPathComponent("group.com.apple.coreservices.useractivityd/shared-pasteboard", isDirectory: true)
        try FileManager.default.createDirectory(at: fakeSharedDir, withIntermediateDirectories: true)

        // 1. iPhone Safari link copy carrying both a shared-pasteboard wrapper fileURL and text/URL.
        let wrapperBlob = fakeSharedDir.appendingPathComponent(UUID().uuidString)
        try Data("wrapper".utf8).write(to: wrapperBlob)

        f.pasteboard.clearContents()
        let linkItem = NSPasteboardItem()
        linkItem.setString(wrapperBlob.absoluteString, forType: .fileURL)
        linkItem.setString("https://paste-it.app/features", forType: .string)
        linkItem.setString("https://paste-it.app/features", forType: .init("public.url"))
        linkItem.setString("", forType: .init(UniversalClipboardSupport.remoteClipboardPasteboardType))
        #expect(f.pasteboard.writeObjects([linkItem]))

        await monitor.flushPendingCapture()
        try? FileManager.default.removeItem(at: wrapperBlob)

        let capturedLink = try #require(f.store.clips.first)
        #expect(capturedLink.primaryType == .url)
        #expect(capturedLink.plainText == "https://paste-it.app/features")
        #expect(f.paste.copyToPasteboard(capturedLink))
        #expect(f.pasteboard.string(forType: .string) == "https://paste-it.app/features")

        // 2. iPhone Notes `com.apple.flat-rtfd` copy without `public.rtf`.
        let attributed = NSAttributedString(
            string: "Formatted note from iPhone",
            attributes: [.font: NSFont.boldSystemFont(ofSize: 15)]
        )
        let rtfdData = try attributed.data(
            from: NSRange(location: 0, length: attributed.length),
            documentAttributes: [.documentType: NSAttributedString.DocumentType.rtfd]
        )

        f.pasteboard.clearContents()
        let rtfdItem = NSPasteboardItem()
        rtfdItem.setData(rtfdData, forType: .rtfd)
        rtfdItem.setString("", forType: .init(UniversalClipboardSupport.remoteClipboardPasteboardType))
        #expect(f.pasteboard.writeObjects([rtfdItem]))

        await monitor.flushPendingCapture()
        let capturedRTFD = try #require(f.store.clips.first)
        #expect(capturedRTFD.primaryType == .richText)
        #expect(capturedRTFD.plainText == "Formatted note from iPhone")
        #expect(capturedRTFD.rtfData?.isEmpty == false)
    }

    @Test
    func remoteJPEGAndStagedSharedPasteboardImageCaptureAndPasteWithPNGFallback() async throws {
        let f = Fixture()
        defer { f.close() }
        let monitor = f.makeSystemMonitor()
        defer { monitor.stop() }

        let jpegData = try Self.makeSyntheticImageData(utType: .jpeg, width: 10, height: 6)

        // 1. Inline `public.jpeg` from iOS (no `public.png` or `public.tiff` on NSPasteboardItem).
        f.pasteboard.clearContents()
        let inlineJPEGItem = NSPasteboardItem()
        inlineJPEGItem.setData(jpegData, forType: .init("public.jpeg"))
        inlineJPEGItem.setString("", forType: .init(UniversalClipboardSupport.remoteClipboardPasteboardType))
        #expect(f.pasteboard.writeObjects([inlineJPEGItem]))

        await monitor.flushPendingCapture()
        let inlineClip = try #require(f.store.clips.first)
        #expect(inlineClip.primaryType == .image)
        #expect(inlineClip.imagePixelWidth == 10)
        #expect(inlineClip.imagePixelHeight == 6)
        #expect(inlineClip.blobRelativePath?.hasSuffix(".jpeg") == true)

        // Writing back to pasteboard emits both original `public.jpeg` AND `public.png` compatibility data.
        #expect(await f.paste.copyToPasteboardAsync(inlineClip))
        #expect(f.pasteboard.data(forType: .init("public.jpeg")) == jpegData)
        #expect(f.pasteboard.data(forType: .png)?.isEmpty == false)

        // 2. Staged extensionless image blob in `shared-pasteboard` (only `public.file-url` + remote marker).
        let fakeSharedDir = f.root
            .appendingPathComponent("com.apple.coreservices.useractivityd/shared-pasteboard", isDirectory: true)
        try FileManager.default.createDirectory(at: fakeSharedDir, withIntermediateDirectories: true)
        let stagedBlobURL = fakeSharedDir.appendingPathComponent(UUID().uuidString)
        let secondJPEG = try Self.makeSyntheticImageData(utType: .jpeg, width: 12, height: 12)
        try secondJPEG.write(to: stagedBlobURL)

        f.pasteboard.clearContents()
        let stagedImageItem = NSPasteboardItem()
        stagedImageItem.setString(stagedBlobURL.absoluteString, forType: .fileURL)
        stagedImageItem.setString(stagedBlobURL.lastPathComponent, forType: .string)
        stagedImageItem.setString("", forType: .init(UniversalClipboardSupport.remoteClipboardPasteboardType))
        #expect(f.pasteboard.writeObjects([stagedImageItem]))

        await monitor.flushPendingCapture()
        // Simulate `useractivityd` wiping `shared-pasteboard`.
        try FileManager.default.removeItem(at: fakeSharedDir)

        let unwrappedImageClip = try #require(f.store.clips.first)
        #expect(unwrappedImageClip.id != inlineClip.id)
        #expect(unwrappedImageClip.primaryType == .image)
        #expect(unwrappedImageClip.plainText.isEmpty)
        #expect(unwrappedImageClip.imagePixelWidth == 12)
        #expect(await f.paste.copyToPasteboardAsync(unwrappedImageClip))
    }

    @Test
    func remoteDocumentInSharedPasteboardPersistsInBlobStoreAndSurvivesSystemCleanup() async throws {
        let f = Fixture()
        defer { f.close() }
        let monitor = f.makeSystemMonitor()
        defer { monitor.stop() }

        let fakeSharedDir = f.root
            .appendingPathComponent("group.com.apple.coreservices.useractivityd/shared-pasteboard/42", isDirectory: true)
        try FileManager.default.createDirectory(at: fakeSharedDir, withIntermediateDirectories: true)
        let stagedPDF = fakeSharedDir.appendingPathComponent("Synthetic-Spec.pdf")
        let pdfPayload = Data("%PDF-1.4\n% synthetic test document\n".utf8)
        try pdfPayload.write(to: stagedPDF)

        f.pasteboard.clearContents()
        let fileItem = NSPasteboardItem()
        fileItem.setString(stagedPDF.absoluteString, forType: .fileURL)
        fileItem.setString("Synthetic-Spec.pdf", forType: .string)
        fileItem.setString("", forType: .init(UniversalClipboardSupport.remoteClipboardPasteboardType))
        #expect(f.pasteboard.writeObjects([fileItem]))

        await monitor.flushPendingCapture()
        // Simulate `useractivityd` deleting its ephemeral `shared-pasteboard` directory.
        try FileManager.default.removeItem(at: fakeSharedDir)

        let docClip = try #require(f.store.clips.first)
        #expect(docClip.primaryType == .file)
        #expect(docClip.title == "Synthetic-Spec.pdf")
        let storedURL = try #require(docClip.storedFileURLs.first)
        #expect(storedURL.lastPathComponent == "Synthetic-Spec.pdf")
        #expect(try Data(contentsOf: storedURL) == pdfPayload)

        // Pasting the clip still succeeds after `shared-pasteboard` is gone.
        #expect(f.paste.copyToPasteboard(docClip))

        // Deleting the clip removes the persisted file and its container subdirectory from `Blobs/`.
        let containerDir = storedURL.deletingLastPathComponent()
        f.store.deleteEverywhere(docClip)
        #expect(!FileManager.default.fileExists(atPath: storedURL.path))
        #expect(!FileManager.default.fileExists(atPath: containerDir.path))
    }

    @Test
    func plainPasteRestoreDoesNotClobberNewerClipboardAndPasteStackYieldsOnceToRemoteClip() async throws {
        let f = Fixture()
        defer { f.close() }
        let monitor = f.makeSystemMonitor()
        defer { monitor.stop() }

        // 1. Temporary plain-text rewrite must not overwrite an incoming remote clip if changeCount advanced.
        f.pasteboard.clearContents()
        let originalItem = NSPasteboardItem()
        originalItem.setString("Original rich text", forType: .string)
        originalItem.setString("<b>Original rich text</b>", forType: .html)
        originalItem.setString("", forType: .init(UniversalClipboardSupport.remoteClipboardPasteboardType))
        #expect(f.pasteboard.writeObjects([originalItem]))

        let snapshot = try #require(f.paste.snapshotGeneralPasteboard())
        #expect(f.paste.writePlainTextToGeneralPasteboard("Original rich text", markTransient: true, currentHostOnly: true))
        let plainWriteCount = f.paste.currentChangeCount

        // Simulate a fresh iPhone Handoff copy arriving while ⌃⌘V waits 300ms for the target app.
        f.pasteboard.clearContents()
        let incomingRemote = NSPasteboardItem()
        incomingRemote.setString("Fresh iPhone copy during plain paste", forType: .string)
        incomingRemote.setString("", forType: .init(UniversalClipboardSupport.remoteClipboardPasteboardType))
        #expect(f.pasteboard.writeObjects([incomingRemote]))

        #expect(!f.paste.restoreGeneralPasteboard(snapshot, onlyIfChangeCountMatches: plainWriteCount))
        #expect(f.pasteboard.string(forType: .string) == "Fresh iPhone copy during plain paste")

        // When changeCount DOES match, restoration succeeds (including `currentHostOnly: true`) and strips the old remote marker.
        #expect(f.paste.writePlainTextToGeneralPasteboard("Original rich text", markTransient: true, currentHostOnly: true))
        let matchingCount = f.paste.currentChangeCount
        #expect(
            f.paste.restoreGeneralPasteboard(
                snapshot,
                onlyIfChangeCountMatches: matchingCount,
                currentHostOnly: true
            )
        )
        #expect(f.pasteboard.string(forType: .html) == "<b>Original rich text</b>")
        #expect(
            f.pasteboard.types?.contains(
                NSPasteboard.PasteboardType(UniversalClipboardSupport.remoteClipboardPasteboardType)
            ) != true
        )

        // 2. Paste Stack with queued local items yields the first ⌘V to a fresh remote clip, then resumes queue.
        //    Also verify releasing ⌘ before releasing V does not leak `isPassingRemoteCommandV` to the next ⌘V.
        f.stack.open()
        f.pasteboard.clearContents()
        f.pasteboard.setString("Local stack item A", forType: .string)
        await monitor.flushPendingCapture()

        f.pasteboard.clearContents()
        f.pasteboard.setString("Local stack item B", forType: .string)
        await monitor.flushPendingCapture()
        #expect(f.stack.items.map(\.plainText) == ["Local stack item A", "Local stack item B"])

        // Remote clip arrives while Paste Stack is open: saved in HistoryStore, not buried in Paste Stack,
        // and first ⌘V yields to the system pasteboard once before resuming the local stack.
        f.pasteboard.clearContents()
        let stackRemote = NSPasteboardItem()
        stackRemote.setString("Urgent iPhone verification code", forType: .string)
        stackRemote.setString("", forType: .init(UniversalClipboardSupport.remoteClipboardPasteboardType))
        #expect(f.pasteboard.writeObjects([stackRemote]))
        await monitor.flushPendingCapture()

        #expect(f.store.clips.first?.plainText == "Urgent iPhone verification code")
        #expect(f.stack.items.map(\.plainText) == ["Local stack item A", "Local stack item B"])
        // First ⌘V keyDown yields to remote clipboard:
        #expect(f.stack.evaluateRemotePassthroughForVKeyEvent(isKeyUp: false, hasCommandOnly: true) == true)
        // User releases ⌘ before releasing V (keyUp arrives with hasCommandOnly == false):
        #expect(f.stack.evaluateRemotePassthroughForVKeyEvent(isKeyUp: true, hasCommandOnly: false) == true)
        // Next normal ⌘V keyDown and keyUp must both be intercepted by Paste Stack (both return false):
        #expect(f.stack.evaluateRemotePassthroughForVKeyEvent(isKeyUp: false, hasCommandOnly: true) == false)
        #expect(f.stack.evaluateRemotePassthroughForVKeyEvent(isKeyUp: true, hasCommandOnly: true) == false)
    }

    @Test
    func zeroByteSharedPasteboardFileRetriesUntilWrittenAndDeduplicatesRepeatedRemoteFiles() async throws {
        let f = Fixture()
        defer { f.close() }
        let monitor = f.makeSystemMonitor(retryDelays: [15_000_000, 25_000_000, 40_000_000, 60_000_000])
        defer { monitor.stop() }

        let stagedDir1 = f.root
            .appendingPathComponent("group.com.apple.coreservices.useractivityd/shared-pasteboard/stream-1", isDirectory: true)
        try FileManager.default.createDirectory(at: stagedDir1, withIntermediateDirectories: true)
        let longCJKName = String(repeating: "跨设备接力季度规划文档", count: 14) + ".pdf"
        let stagedFile1 = stagedDir1.appendingPathComponent("Report.pdf")
        // Create a 0-byte placeholder simulating AWDL write still in flight.
        try Data().write(to: stagedFile1)

        f.pasteboard.clearContents()
        let item1 = NSPasteboardItem()
        item1.setString(stagedFile1.absoluteString, forType: .fileURL)
        item1.setString("Report.pdf", forType: .string)
        item1.setString("", forType: .init(UniversalClipboardSupport.remoteClipboardPasteboardType))
        #expect(f.pasteboard.writeObjects([item1]))

        // First flush sees 0 bytes and schedules retry instead of persisting the transient path.
        await monitor.flushPendingCapture()
        #expect(f.store.clips.isEmpty)

        // Finish writing bytes at the same changeCount; bounded retry must pick it up.
        let pdfBytes = Data("%PDF-1.4\n% streamed remote file\n".utf8)
        try pdfBytes.write(to: stagedFile1, options: .atomic)

        let deadline = ContinuousClock.now + .seconds(3)
        while f.store.clips.isEmpty && ContinuousClock.now < deadline {
            try await Task.sleep(nanoseconds: 15_000_000)
        }
        let firstCapture = try #require(f.store.clips.first)
        #expect(firstCapture.primaryType == .file)
        #expect(firstCapture.copyCount == 1)
        let firstStoredURL = try #require(firstCapture.storedFileURLs.first)
        #expect(!UniversalClipboardSupport.isTransientSharedPasteboardFileURL(firstStoredURL))

        // 1. Consecutive re-copy from a new `shared-pasteboard` UUID directory is suppressed as a consecutive duplicate
        //    AND immediately cleans up the redundant staged blob container.
        let stagedDir2 = f.root
            .appendingPathComponent("group.com.apple.coreservices.useractivityd/shared-pasteboard/stream-2", isDirectory: true)
        try FileManager.default.createDirectory(at: stagedDir2, withIntermediateDirectories: true)
        let stagedFile2 = stagedDir2.appendingPathComponent("Report.pdf")
        try pdfBytes.write(to: stagedFile2)

        f.pasteboard.clearContents()
        let item2 = NSPasteboardItem()
        item2.setString(stagedFile2.absoluteString, forType: .fileURL)
        item2.setString("Report.pdf", forType: .string)
        item2.setString("", forType: .init(UniversalClipboardSupport.remoteClipboardPasteboardType))
        #expect(f.pasteboard.writeObjects([item2]))

        await monitor.flushPendingCapture()
        #expect(f.store.clips.count == 1)
        #expect(f.store.clips.first?.copyCount == 1)
        let consecutiveBlobEntries = try FileManager.default.contentsOfDirectory(atPath: f.store.blobStore.blobsURL.path)
            .filter { !$0.hasPrefix(".") }
        #expect(consecutiveBlobEntries.count == 1)

        // 2. Non-consecutive re-copy after another clip promotes the existing record (`copyCount == 2`)
        //    and also cleans up the newly created container directory.
        f.pasteboard.clearContents()
        f.pasteboard.setString("Intervening clip", forType: .string)
        await monitor.flushPendingCapture()
        #expect(f.store.clips.count == 2)

        let stagedDir3 = f.root
            .appendingPathComponent("group.com.apple.coreservices.useractivityd/shared-pasteboard/stream-3", isDirectory: true)
        try FileManager.default.createDirectory(at: stagedDir3, withIntermediateDirectories: true)
        let stagedFile3 = stagedDir3.appendingPathComponent("Report.pdf")
        try pdfBytes.write(to: stagedFile3)

        f.pasteboard.clearContents()
        let item3 = NSPasteboardItem()
        item3.setString(stagedFile3.absoluteString, forType: .fileURL)
        item3.setString("Report.pdf", forType: .string)
        item3.setString("", forType: .init(UniversalClipboardSupport.remoteClipboardPasteboardType))
        #expect(f.pasteboard.writeObjects([item3]))

        await monitor.flushPendingCapture()
        #expect(f.store.clips.count == 2)
        #expect(f.store.clips.first?.title == "Report.pdf")
        #expect(f.store.clips.first?.copyCount == 2)

        let blobEntries = try FileManager.default.contentsOfDirectory(atPath: f.store.blobStore.blobsURL.path)
            .filter { !$0.hasPrefix(".") }
        #expect(blobEntries.count == 1)

        // Also verify an oversized CJK filename copies cleanly onto APFS via `storeStagedFileOutcome`.
        let sanitizedLong = UniversalClipboardSupport.sanitizeStagedFileName(longCJKName)
        switch f.store.blobStore.storeStagedFileOutcome(from: stagedFile2, sanitizedFileName: sanitizedLong) {
        case .copied(_, let storedLongURL, let containerURL, _):
            #expect(FileManager.default.fileExists(atPath: storedLongURL.path))
            try? FileManager.default.removeItem(at: containerURL)
        default:
            Issue.record("Expected oversized CJK filename to copy after UTF-8 byte truncation")
        }
    }

    nonisolated private final class SpyPromiseProvider: NSObject, NSPasteboardItemDataProvider {
        var provideCount = 0

        func pasteboard(_ pasteboard: NSPasteboard?, item: NSPasteboardItem, provideDataForType type: NSPasteboard.PasteboardType) {
            provideCount += 1
            item.setString("Delayed remote data", forType: type)
        }
    }

    @Test
    func replacingRemoteClipboardFromPasteItNeverPullsOldRemotePromiseAndWritesPublicURL() throws {
        let f = Fixture()
        defer { f.close() }

        let spy = SpyPromiseProvider()
        f.pasteboard.clearContents()
        let promisedRemoteItem = NSPasteboardItem()
        promisedRemoteItem.setString("", forType: .init(UniversalClipboardSupport.remoteClipboardPasteboardType))
        promisedRemoteItem.setDataProvider(spy, forTypes: [.string, .html])
        #expect(f.pasteboard.writeObjects([promisedRemoteItem]))

        let outboundLink = ClipItem(
            title: "https://paste-it.app/download",
            plainText: "https://paste-it.app/download",
            primaryType: .url,
            pasteboardTypes: [NSPasteboard.PasteboardType.string.rawValue],
            fileURLString: nil,
            contentHash: "outbound-url-hash"
        )
        f.store.context.insert(outboundLink)
        try f.store.context.save()

        #expect(f.paste.copyToPasteboard(outboundLink))
        // Replacing a remote clipboard item must not trigger AWDL promise resolution on the old item.
        #expect(spy.provideCount == 0)
        #expect(f.pasteboard.string(forType: .string) == "https://paste-it.app/download")
        #expect(f.pasteboard.string(forType: .init("public.url")) == "https://paste-it.app/download")
    }

    @Test
    func continuityCardAndPrivacySettingsRenderCleanlyInLightAndDarkAppearances() throws {
        let f = Fixture()
        defer { f.close() }

        let remoteClip = ClipItem(
            title: "Synthetic Handoff Snippet — 接力跨设备片段",
            plainText: "Synthetic Handoff Snippet — 接力跨设备片段\nCopied on iPhone, ready on Mac.",
            primaryType: .text,
            pasteboardTypes: [
                UniversalClipboardSupport.remoteClipboardPasteboardType,
                NSPasteboard.PasteboardType.string.rawValue
            ],
            sourceAppName: L10n.tr("source.otherDevice", default: "From Another Device"),
            sourceBundleIdentifier: UniversalClipboardSupport.remoteSourceIdentifier,
            contentHash: "synthetic-handoff-render-hash"
        )
        f.store.context.insert(remoteClip)
        try f.store.context.save()
        f.store.refresh()

        let scratchDir = ProcessInfo.processInfo.environment["PASTEIT_CONTINUITY_SCREENSHOT_DIR"]
            .map { URL(fileURLWithPath: $0, isDirectory: true) }
        if let scratchDir {
            try? FileManager.default.createDirectory(at: scratchDir, withIntermediateDirectories: true)
        }

        for (label, appearanceName) in [("light", NSAppearance.Name.aqua), ("dark", NSAppearance.Name.darkAqua)] {
            let appearance = try #require(NSAppearance(named: appearanceName))

            let cardHost = NSHostingView(
                rootView: ClipCardView(
                    item: remoteClip,
                    historyStore: f.store,
                    isSelected: true,
                    quickIndex: 1
                )
                .frame(width: 238, height: 232)
                .padding(16)
            )
            cardHost.appearance = appearance
            cardHost.frame = NSRect(x: 0, y: 0, width: 270, height: 264)
            cardHost.layoutSubtreeIfNeeded()
            let cardRep = try #require(cardHost.bitmapImageRepForCachingDisplay(in: cardHost.bounds))
            cardHost.cacheDisplay(in: cardHost.bounds, to: cardRep)
            #expect(cardRep.pixelsWide >= 270)
            #expect(cardRep.pixelsHigh >= 264)

            let privacyHost = NSHostingView(
                rootView: PrivacySettingsView(settings: f.settings)
                    .frame(width: 600, height: 640)
            )
            privacyHost.appearance = appearance
            privacyHost.frame = NSRect(x: 0, y: 0, width: 600, height: 640)
            privacyHost.layoutSubtreeIfNeeded()
            let privacyRep = try #require(privacyHost.bitmapImageRepForCachingDisplay(in: privacyHost.bounds))
            privacyHost.cacheDisplay(in: privacyHost.bounds, to: privacyRep)
            #expect(privacyRep.pixelsWide >= 600)
            #expect(privacyRep.pixelsHigh >= 640)

            if let scratchDir {
                if let png = cardRep.representation(using: .png, properties: [:]) {
                    try png.write(to: scratchDir.appendingPathComponent("continuity-card-\(label).png"))
                }
                if let png = privacyRep.representation(using: .png, properties: [:]) {
                    try png.write(to: scratchDir.appendingPathComponent("privacy-settings-\(label).png"))
                }
            }
        }
    }
}
