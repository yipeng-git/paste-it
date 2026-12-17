import AppKit
import Foundation
import ImageIO
import PasteItCore
import UniformTypeIdentifiers

@MainActor
final class PasteController {
    enum PasteMode {
        case normal
        case plainText
    }

    var onPasteboardMutation: ((Int) -> Void)?

    private let blobStore: BlobStore
    private let pasteboard: NSPasteboard

    var currentChangeCount: Int {
        pasteboard.changeCount
    }

    init(blobStore: BlobStore, pasteboard: NSPasteboard = .general) {
        self.blobStore = blobStore
        self.pasteboard = pasteboard
    }

    /// Stages a clip onto the system pasteboard, replacing the previous clipboard contents.
    /// Does not synthesize Command+V; the user pastes manually in the target app.
    @discardableResult
    func copyToPasteboard(_ item: ClipItem, mode: PasteMode = .normal) -> Bool {
        guard let objects = preparedObjects(item, mode: mode, imageData: nil, pngFallbackData: nil) else {
            return false
        }
        return replaceContents(with: objects)
    }

    /// Prepare the image (and PNG fallback for non-PNG/TIFF formats like JPEG/HEIC) off-main
    /// before touching the user's clipboard.
    @discardableResult
    func copyToPasteboardAsync(_ item: ClipItem, mode: PasteMode = .normal) async -> Bool {
        if mode != .normal || item.primaryType != .image {
            return copyToPasteboard(item, mode: mode)
        }
        let path = item.blobRelativePath
        let store = blobStore
        let prepared = await Task.detached(priority: .userInitiated, operation: { () -> (Data, Data?)? in
            guard let data = store.data(for: path) else { return nil }
            let pngFallback = Self.encodePNGFallbackIfNeeded(from: data, pathExtension: (path as NSString?)?.pathExtension)
            return (data, pngFallback)
        }).value
        guard let prepared,
              !Task.isCancelled,
              let objects = preparedObjects(
                item,
                mode: mode,
                imageData: prepared.0,
                pngFallbackData: prepared.1
              ) else {
            return false
        }
        return replaceContents(with: objects)
    }

    /// Roll back a failed write and suppress both the attempt and restoration.
    /// Skip snapshotting an existing Universal Clipboard item so replacing a remote clip
    /// never triggers AWDL promise pulls on `useractivityd` right before `clearContents()`.
    private func replaceContents(with objects: [NSPasteboardWriting]) -> Bool {
        let isReplacingRemote = pasteboard.types?.contains(
            NSPasteboard.PasteboardType(UniversalClipboardSupport.remoteClipboardPasteboardType)
        ) == true
        let snapshot = isReplacingRemote ? nil : snapshotGeneralPasteboard()
        pasteboard.clearContents()
        defer { onPasteboardMutation?(pasteboard.changeCount) }
        if pasteboard.writeObjects(objects) { return true }
        if let snapshot { _ = restoreGeneralPasteboard(snapshot) }
        return false
    }

    /// Stages multiple clips as combined plain text on the system pasteboard.
    @discardableResult
    func copyToPasteboard(_ items: [ClipItem], mode: PasteMode = .normal) -> Bool {
        guard !items.isEmpty else { return false }
        if items.count == 1, let item = items.first {
            return copyToPasteboard(item, mode: mode)
        }

        pasteboard.clearContents()
        let combined = items.map(\.previewText).joined(separator: "\n")
        let wrote = pasteboard.setString(combined, forType: .string)
        onPasteboardMutation?(pasteboard.changeCount)
        return wrote
    }

    /// Deep-copies restorable pasteboard items/types so we can restore after a temporary rewrite.
    /// Excludes transient and remote-clipboard markers so restored items don't impersonate fresh remote events.
    func snapshotGeneralPasteboard() -> GeneralPasteboardSnapshot? {
        guard let pasteboardItems = pasteboard.pasteboardItems, !pasteboardItems.isEmpty else {
            return nil
        }

        var items: [GeneralPasteboardSnapshot.Item] = []
        for pasteboardItem in pasteboardItems {
            var entries: [GeneralPasteboardSnapshot.Entry] = []
            for type in pasteboardItem.types where UniversalClipboardSupport.shouldRestoreSnapshotType(type.rawValue) {
                guard let data = pasteboardItem.data(forType: type), !data.isEmpty else { continue }
                entries.append(.init(type: type, data: data))
            }
            if !entries.isEmpty {
                items.append(.init(entries: entries))
            }
        }
        return items.isEmpty ? nil : GeneralPasteboardSnapshot(items: items)
    }

    /// Plain string currently on the general pasteboard (derives from HTML/RTF/RTFD when needed).
    func plainTextFromGeneralPasteboard() -> String? {
        let item = pasteboard.pasteboardItems?.first
        var plain = item?.string(forType: .string) ?? pasteboard.string(forType: .string) ?? ""
        if plain.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let html = item?.string(forType: .html) ?? pasteboard.string(forType: .html)
            let rtf = item?.data(forType: .rtf) ?? pasteboard.data(forType: .rtf)
            let rtfd = item?.data(forType: .rtfd) ?? pasteboard.data(forType: .rtfd)
            plain = RichPlainText.extract(htmlText: html, rtfData: rtf, rtfdData: rtfd)
        }
        return plain.isEmpty ? nil : plain
    }

    /// Writes plain text only. Marks transient so other clipboard managers ignore the blip.
    /// When `currentHostOnly` is true (used for temporary ⌃⌘V rewrite), prevents broadcasting
    /// the short-lived plain-text rewrite over Handoff / Universal Clipboard to other devices.
    @discardableResult
    func writePlainTextToGeneralPasteboard(
        _ plain: String,
        markTransient: Bool = true,
        currentHostOnly: Bool = false
    ) -> Bool {
        guard !plain.isEmpty else { return false }
        if currentHostOnly {
            _ = pasteboard.prepareForNewContents(with: .currentHostOnly)
        } else {
            pasteboard.clearContents()
        }
        let item = NSPasteboardItem()
        item.setString(plain, forType: .string)
        if markTransient {
            item.setString("", forType: .init("org.nspasteboard.TransientType"))
        }
        guard pasteboard.writeObjects([item]) else { return false }
        onPasteboardMutation?(pasteboard.changeCount)
        return true
    }

    /// Restores a prior deep snapshot onto the general pasteboard.
    /// When `expectedChangeCount` is provided, skips restoration if a newer local or Universal Clipboard
    /// copy arrived while the temporary paste was in flight.
    /// When `currentHostOnly` is true (used after ⌃⌘V temporary plain-text paste), prevents re-broadcasting
    /// the restored clipboard (especially an item that originally came from iPhone) as a fresh Mac copy.
    @discardableResult
    func restoreGeneralPasteboard(
        _ snapshot: GeneralPasteboardSnapshot,
        onlyIfChangeCountMatches expectedChangeCount: Int? = nil,
        currentHostOnly: Bool = false
    ) -> Bool {
        if let expectedChangeCount, pasteboard.changeCount != expectedChangeCount {
            return false
        }
        if currentHostOnly {
            _ = pasteboard.prepareForNewContents(with: .currentHostOnly)
        } else {
            pasteboard.clearContents()
        }
        let objects: [NSPasteboardItem] = snapshot.items.map { item in
            let pasteboardItem = NSPasteboardItem()
            for entry in item.entries {
                pasteboardItem.setData(entry.data, forType: entry.type)
            }
            return pasteboardItem
        }
        guard pasteboard.writeObjects(objects) else { return false }
        onPasteboardMutation?(pasteboard.changeCount)
        return true
    }

    private func preparedObjects(
        _ item: ClipItem,
        mode: PasteMode,
        imageData: Data?,
        pngFallbackData: Data?
    ) -> [NSPasteboardWriting]? {
        if mode == .plainText {
            let text: String
            if item.primaryType == .image { text = item.ocrText ?? item.plainText }
            else { text = item.previewText }
            guard !text.isEmpty else { return nil }
            return [text as NSString]
        }

        let result = NSPasteboardItem()
        switch item.primaryType {
        case .image:
            guard let data = imageData ?? blobStore.data(for: item.blobRelativePath),
                  let source = CGImageSourceCreateWithData(data as CFData, nil),
                  CGImageSourceGetCount(source) > 0 else { return nil }
            let uti = CGImageSourceGetType(source) as String?
            let pathExt = (item.blobRelativePath as NSString?)?.pathExtension
            let format = UniversalClipboardSupport.imageFormat(
                utTypeIdentifier: uti,
                pathExtension: pathExt
            )
            let primaryType = NSPasteboard.PasteboardType(format.pasteboardType)
            result.setData(data, forType: primaryType)
            if primaryType != .png && primaryType != .tiff {
                let fallbackPNG = pngFallbackData
                    ?? Self.encodePNGFallbackIfNeeded(from: data, pathExtension: pathExt)
                if let fallbackPNG {
                    result.setData(fallbackPNG, forType: .png)
                }
            }
            if !item.plainText.isEmpty { result.setString(item.plainText, forType: .string) }
        case .file:
            let urls = item.storedFileURLs
            guard !urls.isEmpty,
                  urls.allSatisfy({ $0.isFileURL && FileManager.default.fileExists(atPath: $0.path) }) else { return nil }
            return urls as [NSURL]
        case .html, .richText, .mixed, .url, .text:
            if !item.plainText.isEmpty { result.setString(item.plainText, forType: .string) }
            if let html = item.htmlText, !html.isEmpty { result.setString(html, forType: .html) }
            if let rtf = item.rtfData, !rtf.isEmpty { result.setData(rtf, forType: .rtf) }
            if item.primaryType == .url {
                let candidateURL = item.fileURLString ?? item.plainText.trimmingCharacters(in: .whitespacesAndNewlines)
                if !candidateURL.isEmpty {
                    result.setString(candidateURL, forType: .init("public.url"))
                }
            }
        }
        guard !result.types.isEmpty else { return nil }
        return [result]
    }

    private nonisolated static func encodePNGFallbackIfNeeded(
        from data: Data,
        pathExtension: String?
    ) -> Data? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              CGImageSourceGetCount(source) > 0 else {
            return nil
        }
        let uti = CGImageSourceGetType(source) as String?
        let format = UniversalClipboardSupport.imageFormat(
            utTypeIdentifier: uti,
            pathExtension: pathExtension
        )
        if format.pasteboardType == NSPasteboard.PasteboardType.png.rawValue
            || format.pasteboardType == NSPasteboard.PasteboardType.tiff.rawValue {
            return nil
        }
        guard let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            return nil
        }
        let out = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            out as CFMutableData,
            UTType.png.identifier as CFString,
            1,
            nil
        ) else {
            return nil
        }
        CGImageDestinationAddImage(destination, cgImage, nil)
        guard CGImageDestinationFinalize(destination) else {
            return nil
        }
        return out as Data
    }
}

/// Raw pasteboard bytes for temporary rewrite → restore (⌃⌘V).
struct GeneralPasteboardSnapshot: Sendable {
    struct Entry: Sendable {
        let type: NSPasteboard.PasteboardType
        let data: Data
    }

    struct Item: Sendable {
        let entries: [Entry]
    }

    let items: [Item]
}
