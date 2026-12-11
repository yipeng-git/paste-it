import Foundation

/// Preset item-count caps for clipboard history (`0` = unlimited, managed by storage quota & retention).
public enum HistoryItemLimitPreset: Int, CaseIterable, Identifiable, Sendable {
    case unlimited = 0
    case items500 = 500
    case items1000 = 1_000
    case items5000 = 5_000
    case items10000 = 10_000
    case items50000 = 50_000

    public var id: Int { rawValue }
    public var count: Int { rawValue }

    public static func enforcesCountLimit(_ maxHistoryItems: Int) -> Bool {
        maxHistoryItems > 0
    }
}

/// Preset binary attachment storage quotas offered as one-click options in Settings.
public enum StorageLimitPreset: Int, CaseIterable, Identifiable, Sendable {
    case mb512 = 512
    case gb1 = 1024
    case gb2 = 2048
    case gb5 = 5120
    case gb10 = 10240

    public var id: Int { rawValue }
    public var megabytes: Int { rawValue }

    public var label: String {
        Self.formatMegabytes(rawValue)
    }

    public static func formatMegabytes(_ megabytes: Int) -> String {
        if megabytes >= 1024, megabytes % 1024 == 0 {
            return "\(megabytes / 1024) GB"
        }
        if megabytes >= 1024 {
            let gb = Double(megabytes) / 1024.0
            return String(format: "%.1f GB", gb)
        }
        return "\(megabytes) MB"
    }
}

/// Snapshot of on-disk footprint under Paste It's Application Support directory.
public struct StorageUsageSummary: Equatable, Sendable {
    public let blobsBytes: Int64
    public let thumbnailsBytes: Int64
    public let databaseBytes: Int64

    public init(blobsBytes: Int64 = 0, thumbnailsBytes: Int64 = 0, databaseBytes: Int64 = 0) {
        self.blobsBytes = max(0, blobsBytes)
        self.thumbnailsBytes = max(0, thumbnailsBytes)
        self.databaseBytes = max(0, databaseBytes)
    }

    public var totalBytes: Int64 {
        blobsBytes + thumbnailsBytes + databaseBytes
    }

    public var binaryBytes: Int64 {
        blobsBytes + thumbnailsBytes
    }

    /// Normalized segment widths (`0...1`, sum `<= 1`) against the configured binary limit.
    /// If total usage exceeds the configured quota before pruning, segments scale proportionally.
    public func normalizedSegments(limitMegabytes: Int) -> (blobs: Double, thumbnails: Double, database: Double) {
        let limitBytes = max(Int64(1), Int64(max(1, limitMegabytes)) * 1024 * 1024)
        let denominator = Double(max(limitBytes, totalBytes))
        guard totalBytes > 0 else { return (0, 0, 0) }

        let rawBlobs = Double(blobsBytes) / denominator
        let rawThumbs = Double(thumbnailsBytes) / denominator
        let rawDb = Double(databaseBytes) / denominator
        return (
            min(1, max(0, rawBlobs)),
            min(1, max(0, rawThumbs)),
            min(1, max(0, rawDb))
        )
    }

    /// Measures `Blobs/`, `Thumbnails/`, and `history.store*` off the main thread.
    public static func measure(rootURL: URL, fileManager: FileManager = .default) -> StorageUsageSummary {
        let blobs = directorySize(at: rootURL.appendingPathComponent("Blobs", isDirectory: true), fileManager: fileManager)
        let thumbs = directorySize(at: rootURL.appendingPathComponent("Thumbnails", isDirectory: true), fileManager: fileManager)

        let dbNames = ["history.store", "history.store-wal", "history.store-shm"]
        let dbBytes = dbNames.reduce(Int64(0)) { partial, name in
            partial + singleFileSize(at: rootURL.appendingPathComponent(name, isDirectory: false), fileManager: fileManager)
        }

        return StorageUsageSummary(
            blobsBytes: blobs,
            thumbnailsBytes: thumbs,
            databaseBytes: dbBytes
        )
    }

    private static func directorySize(at directoryURL: URL, fileManager: FileManager) -> Int64 {
        guard let enumerator = fileManager.enumerator(
            at: directoryURL,
            includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey],
            options: [.skipsHiddenFiles]
        ) else {
            return 0
        }

        var total: Int64 = 0
        for case let fileURL as URL in enumerator {
            guard let values = try? fileURL.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey]),
                  values.isRegularFile == true,
                  let size = values.fileSize else {
                continue
            }
            total += Int64(max(0, size))
        }
        return total
    }

    private static func singleFileSize(at fileURL: URL, fileManager: FileManager) -> Int64 {
        guard let values = try? fileURL.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey]),
              values.isRegularFile == true,
              let size = values.fileSize else {
            return 0
        }
        return Int64(max(0, size))
    }
}
