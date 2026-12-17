import Foundation

enum ContentIdentity {
    static func duplicateKey(
        primaryType: ClipType,
        plainText: String,
        fileURLString: String?,
        ocrText: String?,
        contentHash: String
    ) -> String {
        if primaryType == .file, hasManagedStagedBlobFileURL(fileURLString) {
            return "stagedFile:\(contentHash)"
        }

        if let normalizedText = normalize(plainText) {
            return "text:\(normalizedText)"
        }

        if let normalizedURL = normalize(fileURLString) {
            return "url:\(normalizedURL)"
        }

        if primaryType == .image {
            return "image:\(contentHash)"
        }

        if let normalizedOCRText = normalize(ocrText) {
            return "ocr:\(normalizedOCRText)"
        }

        return "hash:\(contentHash)"
    }

    private static func hasManagedStagedBlobFileURL(_ raw: String?) -> Bool {
        guard let raw else { return false }
        for line in raw.split(whereSeparator: \.isNewline) {
            guard let url = URL(string: String(line)), url.isFileURL else { continue }
            let components = url.standardizedFileURL.pathComponents
            if let blobsIndex = components.lastIndex(of: "Blobs"),
               blobsIndex + 2 == components.count - 1,
               UUID(uuidString: components[blobsIndex + 1]) != nil {
                return true
            }
        }
        return false
    }

    private static func normalize(_ value: String?) -> String? {
        guard let value else { return nil }

        let normalized = value
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return normalized.isEmpty ? nil : normalized
    }
}

extension CapturedClip {
    var duplicateContentKey: String {
        ContentIdentity.duplicateKey(
            primaryType: primaryType,
            plainText: plainText,
            fileURLString: fileURLString,
            ocrText: ocrText,
            contentHash: contentHash
        )
    }
}

extension ClipItem {
    var duplicateContentKey: String {
        ContentIdentity.duplicateKey(
            primaryType: primaryType,
            plainText: plainText,
            fileURLString: fileURLString,
            ocrText: ocrText,
            contentHash: contentHash
        )
    }
}
