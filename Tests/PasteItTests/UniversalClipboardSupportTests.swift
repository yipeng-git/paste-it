import AppKit
import Foundation
import Testing
@testable import PasteItCore

@Suite("UniversalClipboardSupport")
struct UniversalClipboardSupportTests {
    @Test
    func remoteClipboardDetectionAndCandidateTypes() {
        let remoteTypes = ["com.apple.is-remote-clipboard", "public.heic"]
        #expect(UniversalClipboardSupport.isRemoteClipboard(types: remoteTypes))
        #expect(UniversalClipboardSupport.declaresPotentiallyCapturableType(remoteTypes))
        #expect(UniversalClipboardSupport.declaresPotentiallyCapturableType(["com.apple.flat-rtfd"]))
        #expect(UniversalClipboardSupport.declaresPotentiallyCapturableType(["dyn.ah62d4rv4gu8yc6durvwwa3xmrvw1gkdusm1044pxqyuha2pxsvw0e55bsmwca7d3sbwu"]))
        #expect(!UniversalClipboardSupport.isRemoteClipboard(types: ["public.utf8-plain-text"]))
        #expect(!UniversalClipboardSupport.declaresPotentiallyCapturableType(["com.example.internal-cursor-token"]))

        let candidates = UniversalClipboardSupport.candidateImageTypes(
            from: ["public.tiff", "public.heic", "public.jpeg"]
        )
        #expect(candidates.map(\.type) == ["public.jpeg", "public.heic", "public.tiff"])
    }

    @Test
    func transientSharedPasteboardDetection() {
        let groupURL = URL(
            fileURLWithPath: "/tmp/Library/Group Containers/group.com.apple.coreservices.useractivityd/shared-pasteboard/8E8C4E7D-DBE8-464F-9D3A-093E752D6F54"
        )
        let cacheURL = URL(
            fileURLWithPath: "/tmp/Library/Caches/com.apple.coreservices.useractivityd/shared-pasteboard/items/photo.jpeg"
        )
        let varFoldersURL = URL(
            fileURLWithPath: "/var/folders/xx/yy/T/com.apple.useractivityd/shared-pasteboard/item.rtfd"
        )
        let localDocURL = URL(fileURLWithPath: "/tmp/Documents/Report.pdf")

        #expect(UniversalClipboardSupport.isTransientSharedPasteboardFileURL(groupURL))
        #expect(UniversalClipboardSupport.isTransientSharedPasteboardFileURL(cacheURL))
        #expect(UniversalClipboardSupport.isTransientSharedPasteboardFileURL(varFoldersURL))
        #expect(!UniversalClipboardSupport.isTransientSharedPasteboardFileURL(localDocURL))
    }

    @Test
    func unwrapRemoteWrapperFilesSeparatesInlineContentFromRealFiles() {
        let wrapperURL = URL(
            fileURLWithPath: "/tmp/group.com.apple.coreservices.useractivityd/shared-pasteboard/8E8C4E7D-DBE8-464F-9D3A-093E752D6F54"
        )

        // 1. Remote text copy carrying a transient wrapper file URL (Maccy #397).
        let textUnwrap = UniversalClipboardSupport.unwrapRemoteWrapperFiles(
            fileURLs: [wrapperURL],
            isRemoteClipboard: true,
            explicitPlainText: "Synthetic text from iPhone",
            hasWebURL: false,
            hasHTML: false,
            hasRTF: false,
            hasInlineImage: false
        )
        #expect(textUnwrap.effectiveFileURLs.isEmpty)
        #expect(textUnwrap.strippedWrapperFileURLs == [wrapperURL])

        // 2. Remote HTML/RTF/Image copy whose plain text was set to the wrapper's filename.
        let richUnwrap = UniversalClipboardSupport.unwrapRemoteWrapperFiles(
            fileURLs: [wrapperURL],
            isRemoteClipboard: true,
            explicitPlainText: wrapperURL.lastPathComponent,
            hasWebURL: false,
            hasHTML: false,
            hasRTF: true,
            hasInlineImage: false
        )
        #expect(richUnwrap.effectiveFileURLs.isEmpty)
        #expect(richUnwrap.plainTextWasWrapperPath)

        // 3. Genuine document copied in iOS Files.app (only fileURL + matching filename string).
        let docURL = URL(
            fileURLWithPath: "/tmp/group.com.apple.coreservices.useractivityd/shared-pasteboard/99/Quarterly-Plan.pdf"
        )
        let docUnwrap = UniversalClipboardSupport.unwrapRemoteWrapperFiles(
            fileURLs: [docURL],
            isRemoteClipboard: true,
            explicitPlainText: "Quarterly-Plan.pdf",
            hasWebURL: false,
            hasHTML: false,
            hasRTF: false,
            hasInlineImage: false
        )
        #expect(docUnwrap.effectiveFileURLs == [docURL])
        #expect(docUnwrap.strippedWrapperFileURLs.isEmpty)

        // 4. Local Finder file copy with TIFF icon preview is never stripped.
        let localFinderURL = URL(fileURLWithPath: "/tmp/photo.png")
        let finderUnwrap = UniversalClipboardSupport.unwrapRemoteWrapperFiles(
            fileURLs: [localFinderURL],
            isRemoteClipboard: false,
            explicitPlainText: "photo.png",
            hasWebURL: false,
            hasHTML: false,
            hasRTF: false,
            hasInlineImage: true
        )
        #expect(finderUnwrap.effectiveFileURLs == [localFinderURL])
    }

    @Test
    func sanitizeStagedFileNameBlocksTraversalAndReplacesUUIDBlobs() {
        #expect(
            UniversalClipboardSupport.sanitizeStagedFileName("../../etc/passwd")
                == "passwd"
        )
        #expect(
            UniversalClipboardSupport.sanitizeStagedFileName("...hidden:file\n.txt")
                == "hiddenfile.txt"
        )
        #expect(
            UniversalClipboardSupport.sanitizeStagedFileName(
                "8E8C4E7D-DBE8-464F-9D3A-093E752D6F54",
                fallbackExtension: "pdf"
            ) == "Shared-Item.pdf"
        )
        #expect(
            UniversalClipboardSupport.sanitizeStagedFileName("Quarterly Report 季度报告.pdf")
                == "Quarterly Report 季度报告.pdf"
        )

        // Long CJK stem + oversized CJK extension must stay strictly within UTF-8 byte budget (< NAME_MAX 255).
        let hugeCJK = String(repeating: "跨设备通用剪贴板超长文件名验证", count: 16)
            + "."
            + String(repeating: "超长扩展名", count: 10)
        let sanitizedHuge = UniversalClipboardSupport.sanitizeStagedFileName(hugeCJK)
        #expect(!sanitizedHuge.isEmpty)
        #expect(sanitizedHuge.utf8.count <= 180)
        #expect((sanitizedHuge as NSString).pathExtension.utf8.count <= 32)
    }

    @Test
    func snapshotRestoreFilterExcludesRemoteAndTransientMarkers() {
        #expect(!UniversalClipboardSupport.shouldRestoreSnapshotType("com.apple.is-remote-clipboard"))
        #expect(!UniversalClipboardSupport.shouldRestoreSnapshotType("org.nspasteboard.TransientType"))
        #expect(!UniversalClipboardSupport.shouldRestoreSnapshotType("org.nspasteboard.AutoGeneratedType"))
        #expect(!UniversalClipboardSupport.shouldRestoreSnapshotType("dyn.ah62d4rv4gu8y"))
        #expect(UniversalClipboardSupport.shouldRestoreSnapshotType("public.utf8-plain-text"))
        #expect(UniversalClipboardSupport.shouldRestoreSnapshotType("public.jpeg"))
        #expect(UniversalClipboardSupport.shouldRestoreSnapshotType("public.heic"))
    }

    @Test
    func outboundDaemonDesyncDetectedOnlyWhenPboardStartedAfterUseractivityd() {
        #expect(
            UniversalClipboardSupport.hasOutboundDaemonDesync(
                useractivitydStart: 1_700_000_000,
                pboardStart: 1_700_600_000
            )
        )
        #expect(
            !UniversalClipboardSupport.hasOutboundDaemonDesync(
                useractivitydStart: 1_700_000_000,
                pboardStart: 1_700_000_002
            )
        )
        #expect(
            !UniversalClipboardSupport.hasOutboundDaemonDesync(
                useractivitydStart: 1_700_600_000,
                pboardStart: 1_700_000_000
            )
        )
        #expect(!UniversalClipboardSupport.hasOutboundDaemonDesync(useractivitydStart: nil, pboardStart: 100))
    }

    @Test
    @MainActor
    func richPlainTextExtractsFromRTFDDataAndStagedBundle() throws {
        let attributed = NSAttributedString(
            string: "Synthetic iOS Notes RTFD",
            attributes: [.font: NSFont.boldSystemFont(ofSize: 16)]
        )
        let fullRange = NSRange(location: 0, length: attributed.length)
        let rtfdData = try attributed.data(
            from: fullRange,
            documentAttributes: [.documentType: NSAttributedString.DocumentType.rtfd]
        )

        let fromData = try #require(RichPlainText.extractFromRTFD(rtfdData))
        #expect(fromData.plainText == "Synthetic iOS Notes RTFD")
        #expect(fromData.rtfData?.isEmpty == false)
        #expect(RichPlainText.extract(htmlText: nil, rtfData: nil, rtfdData: rtfdData) == "Synthetic iOS Notes RTFD")

        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("PasteIt-RTFD-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let bundleURL = tempDir.appendingPathComponent("Note.rtfd")
        let wrapper = try attributed.fileWrapper(
            from: fullRange,
            documentAttributes: [.documentType: NSAttributedString.DocumentType.rtfd]
        )
        try wrapper.write(to: bundleURL, options: .atomic, originalContentsURL: nil)

        let fromURL = try #require(RichPlainText.extractFromRichTextURL(bundleURL))
        #expect(fromURL.plainText == "Synthetic iOS Notes RTFD")
        #expect(fromURL.rtfData?.isEmpty == false)
    }
}
