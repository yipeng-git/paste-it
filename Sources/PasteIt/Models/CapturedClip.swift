import AppKit
import Foundation

struct CapturedClip: Sendable {
    let title: String
    let plainText: String
    let htmlText: String?
    let rtfData: Data?
    let primaryType: ClipType
    let pasteboardTypes: [String]
    let sourceAppName: String?
    let sourceBundleIdentifier: String?
    let blobRelativePath: String?
    let thumbnailRelativePath: String?
    let fileURLString: String?
    let ocrText: String?
    let linkTitle: String?
    let linkIconRelativePath: String?
    let linkImageRelativePath: String?
    let imagePixelWidth: Int?
    let imagePixelHeight: Int?
    let contentHash: String
    /// When set, OCR runs after insert using this on-disk blob (not kept in RAM).
    let pendingOCRBlobRelativePath: String?
    /// True when the pasteboard change carried Apple Continuity's `com.apple.is-remote-clipboard` marker.
    let isRemoteClipboard: Bool

    init(
        title: String,
        plainText: String,
        htmlText: String?,
        rtfData: Data?,
        primaryType: ClipType,
        pasteboardTypes: [String],
        sourceAppName: String?,
        sourceBundleIdentifier: String?,
        blobRelativePath: String?,
        thumbnailRelativePath: String?,
        fileURLString: String?,
        ocrText: String?,
        linkTitle: String?,
        linkIconRelativePath: String?,
        linkImageRelativePath: String?,
        imagePixelWidth: Int?,
        imagePixelHeight: Int?,
        contentHash: String,
        pendingOCRBlobRelativePath: String?,
        isRemoteClipboard: Bool = false
    ) {
        self.title = title
        self.plainText = plainText
        self.htmlText = htmlText
        self.rtfData = rtfData
        self.primaryType = primaryType
        self.pasteboardTypes = pasteboardTypes
        self.sourceAppName = sourceAppName
        self.sourceBundleIdentifier = sourceBundleIdentifier
        self.blobRelativePath = blobRelativePath
        self.thumbnailRelativePath = thumbnailRelativePath
        self.fileURLString = fileURLString
        self.ocrText = ocrText
        self.linkTitle = linkTitle
        self.linkIconRelativePath = linkIconRelativePath
        self.linkImageRelativePath = linkImageRelativePath
        self.imagePixelWidth = imagePixelWidth
        self.imagePixelHeight = imagePixelHeight
        self.contentHash = contentHash
        self.pendingOCRBlobRelativePath = pendingOCRBlobRelativePath
        self.isRemoteClipboard = isRemoteClipboard
    }

    func makeModel() -> ClipItem {
        ClipItem(
            title: title,
            plainText: plainText,
            htmlText: htmlText,
            rtfData: rtfData,
            primaryType: primaryType,
            pasteboardTypes: pasteboardTypes,
            sourceAppName: sourceAppName,
            sourceBundleIdentifier: sourceBundleIdentifier,
            sourceIconPNG: nil,
            blobRelativePath: blobRelativePath,
            thumbnailRelativePath: thumbnailRelativePath,
            fileURLString: fileURLString,
            ocrText: ocrText,
            linkTitle: linkTitle,
            linkIconRelativePath: linkIconRelativePath,
            linkImageRelativePath: linkImageRelativePath,
            imagePixelWidth: imagePixelWidth,
            imagePixelHeight: imagePixelHeight,
            contentHash: contentHash
        )
    }
}
