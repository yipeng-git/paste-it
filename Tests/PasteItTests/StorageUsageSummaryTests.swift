import Foundation
import PasteItCore
import Testing

struct StorageUsageSummaryTests {
    @Test
    func presetLabelsFormatMegabytesAndGigabytes() {
        #expect(StorageLimitPreset.mb512.label == "512 MB")
        #expect(StorageLimitPreset.gb1.label == "1 GB")
        #expect(StorageLimitPreset.gb2.label == "2 GB")
        #expect(StorageLimitPreset.gb5.label == "5 GB")
        #expect(StorageLimitPreset.gb10.label == "10 GB")
        #expect(StorageLimitPreset.formatMegabytes(1536) == "1.5 GB")
    }

    @Test
    func normalizedSegmentsStayWithinUnitRangeWhenUnderAndOverQuota() {
        let mib: Int64 = 1024 * 1024
        let under = StorageUsageSummary(
            blobsBytes: 256 * mib,
            thumbnailsBytes: 128 * mib,
            databaseBytes: 128 * mib
        )
        let underSegs = under.normalizedSegments(limitMegabytes: 1024)
        #expect(abs(underSegs.blobs - 0.25) < 0.0001)
        #expect(abs(underSegs.thumbnails - 0.125) < 0.0001)
        #expect(abs(underSegs.database - 0.125) < 0.0001)

        // Over quota before pruning: segments must scale cleanly so sum == 1.0 instead of overflowing.
        let over = StorageUsageSummary(
            blobsBytes: 1200 * mib,
            thumbnailsBytes: 400 * mib,
            databaseBytes: 400 * mib
        )
        let overSegs = over.normalizedSegments(limitMegabytes: 1024)
        let sum = overSegs.blobs + overSegs.thumbnails + overSegs.database
        #expect(abs(sum - 1.0) < 0.0001)
        #expect(abs(overSegs.blobs - 0.6) < 0.0001)
    }

    @Test
    func measureReadsSyntheticApplicationSupportTree() throws {
        let fm = FileManager.default
        let tempRoot = fm.temporaryDirectory.appendingPathComponent("PasteItStorageTest-\(UUID().uuidString)", isDirectory: true)
        defer { try? fm.removeItem(at: tempRoot) }

        let blobsDir = tempRoot.appendingPathComponent("Blobs", isDirectory: true)
        let thumbsDir = tempRoot.appendingPathComponent("Thumbnails", isDirectory: true)
        try fm.createDirectory(at: blobsDir, withIntermediateDirectories: true)
        try fm.createDirectory(at: thumbsDir, withIntermediateDirectories: true)

        try Data(repeating: 0x41, count: 4096).write(to: blobsDir.appendingPathComponent("a.png"))
        try Data(repeating: 0x42, count: 1024).write(to: thumbsDir.appendingPathComponent("t.png"))
        try Data(repeating: 0x43, count: 2048).write(to: tempRoot.appendingPathComponent("history.store"))
        try Data(repeating: 0x44, count: 512).write(to: tempRoot.appendingPathComponent("history.store-wal"))

        let summary = StorageUsageSummary.measure(rootURL: tempRoot, fileManager: fm)
        #expect(summary.blobsBytes == 4096)
        #expect(summary.thumbnailsBytes == 1024)
        #expect(summary.databaseBytes == 2560)
        #expect(summary.binaryBytes == 5120)
        #expect(summary.totalBytes == 7680)
    }

    @Test
    func keyTokenIncludesPauseCaptureShortcutLetter() {
        #expect(InteractiveKeyToken.t.symbol == "T")
        #expect(InteractiveKeyToken.t.isModifier == false)
    }

    @Test
    func historyItemLimitPresetTreatsZeroAsUnlimited() {
        #expect(HistoryItemLimitPreset.unlimited.count == 0)
        #expect(HistoryItemLimitPreset.enforcesCountLimit(0) == false)
        #expect(HistoryItemLimitPreset.enforcesCountLimit(-1) == false)
        #expect(HistoryItemLimitPreset.enforcesCountLimit(500) == true)
    }
}
