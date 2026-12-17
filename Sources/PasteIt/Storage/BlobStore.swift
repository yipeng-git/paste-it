import AppKit
import Foundation
import ImageIO
import UniformTypeIdentifiers

final class BlobStore: @unchecked Sendable {
    private let fileManager = FileManager.default
    private let protectionLock = NSLock()
    private var undoProtectedPaths = Set<String>()
    private var savedProtectedPaths = Set<String>()

    func protectForUndo(_ paths: Set<String>) {
        protectionLock.lock()
        defer { protectionLock.unlock() }
        undoProtectedPaths = Set(paths.map {
            rootURL.appendingPathComponent($0).standardizedFileURL.resolvingSymlinksInPath().path
        })
    }

    /// Protects attachments belonging to Pinned or custom-folder clips during background storage pruning.
    func protectSaved(_ paths: Set<String>) {
        protectionLock.lock()
        defer { protectionLock.unlock() }
        savedProtectedPaths = Set(paths.map {
            rootURL.appendingPathComponent($0).standardizedFileURL.resolvingSymlinksInPath().path
        })
    }

    func totalBytes(for relativePaths: Set<String>) -> Int64 {
        var sum: Int64 = 0
        for rel in relativePaths {
            let fileURL = rootURL.appendingPathComponent(rel)
            if let values = try? fileURL.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey]),
               values.isRegularFile == true,
               let size = values.fileSize {
                sum += Int64(max(0, size))
            }
        }
        return sum
    }

    func removeFiles(for relativePaths: Set<String>) {
        protectionLock.lock()
        let protected = undoProtectedPaths.union(savedProtectedPaths)
        protectionLock.unlock()

        for rel in relativePaths {
            let fileURL = rootURL.appendingPathComponent(rel)
            let canonical = fileURL.standardizedFileURL.resolvingSymlinksInPath().path
            guard !protected.contains(canonical) else { continue }
            try? fileManager.removeItem(at: fileURL)
            removeEmptyBlobParentIfNeeded(of: fileURL)
        }
    }

    let rootURL: URL
    let blobsURL: URL
    let thumbnailsURL: URL

    convenience init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        self.init(rootURL: appSupport.appendingPathComponent("PasteIt", isDirectory: true))
    }

    /// Custom root (used by Agent API ephemeral screenshot sessions).
    init(rootURL: URL) {
        self.rootURL = rootURL
        blobsURL = rootURL.appendingPathComponent("Blobs", isDirectory: true)
        thumbnailsURL = rootURL.appendingPathComponent("Thumbnails", isDirectory: true)
        createDirectories()
    }

    @discardableResult
    func store(data: Data, preferredExtension: String, id: UUID = UUID()) throws -> String {
        createDirectories()
        let fileName = "\(id.uuidString).\(preferredExtension)"
        let url = blobsURL.appendingPathComponent(fileName)
        try data.write(to: url, options: [.atomic])
        return relativePath(for: url)
    }

    enum StagedFileCopyOutcome {
        case copied(relativePath: String, storedURL: URL, containerURL: URL, contentSHA256: String)
        case incompleteOrMissing
        case skippedNonRegularOrOversize
    }

    /// Copies an ephemeral regular file (such as a `useractivityd` Universal Clipboard staging file)
    /// into `Blobs/<UUID>/<sanitizedFileName>` so history paste survives system temp cleanup.
    func storeStagedFileOutcome(
        from sourceURL: URL,
        sanitizedFileName: String,
        id: UUID = UUID(),
        maxBytes: Int64 = 64 * 1024 * 1024
    ) -> StagedFileCopyOutcome {
        guard sourceURL.isFileURL else { return .skippedNonRegularOrOversize }
        guard fileManager.fileExists(atPath: sourceURL.path) else {
            return .incompleteOrMissing
        }
        guard let values = try? sourceURL.resourceValues(
            forKeys: [.isRegularFileKey, .isDirectoryKey, .isSymbolicLinkKey, .fileSizeKey]
        ) else {
            return .incompleteOrMissing
        }
        if values.isSymbolicLink == true || values.isDirectory == true || values.isRegularFile != true {
            return .skippedNonRegularOrOversize
        }
        let byteCount = Int64(values.fileSize ?? 0)
        // A 0-byte file in `shared-pasteboard` typically means `useractivityd` created the target
        // placeholder and is still writing AWDL bytes; retry rather than storing the ephemeral URL.
        if byteCount <= 0 {
            return .incompleteOrMissing
        }
        if byteCount > maxBytes {
            return .skippedNonRegularOrOversize
        }

        createDirectories()
        let containerURL = blobsURL.appendingPathComponent(id.uuidString, isDirectory: true)
        do {
            try fileManager.createDirectory(at: containerURL, withIntermediateDirectories: true)
            let destinationURL = containerURL.appendingPathComponent(sanitizedFileName, isDirectory: false)
            if fileManager.fileExists(atPath: destinationURL.path) {
                try fileManager.removeItem(at: destinationURL)
            }
            try fileManager.copyItem(at: sourceURL, to: destinationURL)
            let mapped = try Data(contentsOf: destinationURL, options: .mappedIfSafe)
            guard !mapped.isEmpty else {
                try? fileManager.removeItem(at: containerURL)
                return .incompleteOrMissing
            }
            let digest = DataHashing.sha256(mapped)
            return .copied(
                relativePath: relativePath(for: destinationURL),
                storedURL: destinationURL,
                containerURL: containerURL,
                contentSHA256: digest
            )
        } catch {
            try? fileManager.removeItem(at: containerURL)
            return .incompleteOrMissing
        }
    }

    /// Stores a thumbnail via ImageIO and returns the relative path plus source pixel size.
    @discardableResult
    func storeThumbnail(
        fromImageData data: Data,
        id: UUID = UUID(),
        maxDimension: CGFloat = 360
    ) throws -> (path: String, pixelWidth: Int, pixelHeight: Int)? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            return nil
        }

        let pixelWidth: Int
        let pixelHeight: Int
        if let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] {
            pixelWidth = props[kCGImagePropertyPixelWidth] as? Int ?? 0
            pixelHeight = props[kCGImagePropertyPixelHeight] as? Int ?? 0
        } else {
            pixelWidth = 0
            pixelHeight = 0
        }

        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: Int(maxDimension),
            kCGImageSourceShouldCacheImmediately: true
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }

        createDirectories()
        let url = thumbnailsURL.appendingPathComponent("\(id.uuidString).png")
        guard let destination = CGImageDestinationCreateWithURL(
            url as CFURL,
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

        return (relativePath(for: url), pixelWidth, pixelHeight)
    }

    /// Legacy NSImage path kept for callers that only have a decoded image.
    @discardableResult
    func storeThumbnail(for image: NSImage, id: UUID = UUID()) throws -> String? {
        guard let tiff = image.tiffRepresentation else { return nil }
        return try storeThumbnail(fromImageData: tiff, id: id)?.path
    }

    func url(for relativePath: String?) -> URL? {
        guard let relativePath else { return nil }
        return rootURL.appendingPathComponent(relativePath)
    }

    func data(for relativePath: String?) -> Data? {
        guard let url = url(for: relativePath) else { return nil }
        return try? Data(contentsOf: url)
    }

    /// Reads pixel dimensions from the image file header without fully decoding.
    func pixelSize(for relativePath: String?) -> (width: Int, height: Int)? {
        guard let url = url(for: relativePath),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = props[kCGImagePropertyPixelWidth] as? Int,
              let height = props[kCGImagePropertyPixelHeight] as? Int,
              width > 0, height > 0 else {
            return nil
        }
        return (width, height)
    }

    func prune(maxMegabytes: Int) {
        let limitBytes = maxMegabytes * 1024 * 1024
        guard let enumerator = fileManager.enumerator(
            at: blobsURL,
            includingPropertiesForKeys: [.isRegularFileKey, .contentModificationDateKey, .fileSizeKey],
            options: [.skipsHiddenFiles]
        ) else {
            return
        }

        var files: [(URL, Date, Int)] = []
        for case let url as URL in enumerator {
            guard let values = try? url.resourceValues(
                forKeys: [.isRegularFileKey, .contentModificationDateKey, .fileSizeKey]
            ),
            values.isRegularFile == true else {
                continue
            }
            files.append((url, values.contentModificationDate ?? .distantPast, values.fileSize ?? 0))
        }

        let total = files.reduce(0) { $0 + $1.2 }
        guard total > limitBytes else { return }

        var runningTotal = total
        for file in files.sorted(by: { $0.1 < $1.1 }) {
            // Check dynamically: an undo or pin can happen while this background prune is running.
            protectionLock.lock()
            let canonical = file.0.standardizedFileURL.resolvingSymlinksInPath().path
            let isProtected = undoProtectedPaths.contains(canonical) || savedProtectedPaths.contains(canonical)
            var removed = false
            if !isProtected {
                do {
                    try fileManager.removeItem(at: file.0)
                    runningTotal -= file.2
                    removed = true
                } catch { /* Retry cleanup later; do not count a failed removal. */ }
            }
            protectionLock.unlock()
            if removed {
                removeEmptyBlobParentIfNeeded(of: file.0)
            }
            if runningTotal <= limitBytes { break }
        }
    }

    private func removeEmptyBlobParentIfNeeded(of fileURL: URL) {
        let parent = fileURL.deletingLastPathComponent()
        let canonicalParent = parent.standardizedFileURL.resolvingSymlinksInPath().path
        let canonicalBlobs = blobsURL.standardizedFileURL.resolvingSymlinksInPath().path
        guard canonicalParent != canonicalBlobs,
              canonicalParent.hasPrefix(canonicalBlobs + "/") else {
            return
        }
        if let remaining = try? fileManager.contentsOfDirectory(atPath: parent.path),
           remaining.isEmpty {
            try? fileManager.removeItem(at: parent)
        }
    }

    private func relativePath(for url: URL) -> String {
        let root = rootURL.path + "/"
        return url.path.replacingOccurrences(of: root, with: "")
    }

    private func createDirectories() {
        try? fileManager.createDirectory(at: blobsURL, withIntermediateDirectories: true)
        try? fileManager.createDirectory(at: thumbnailsURL, withIntermediateDirectories: true)
    }
}
