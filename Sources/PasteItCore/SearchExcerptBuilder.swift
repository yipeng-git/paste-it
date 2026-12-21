import Foundation

/// Builds compact, single-line OCR match excerpts for image cards during search.
public enum SearchExcerptBuilder {
    public static func ocrExcerpt(
        in ocrText: String?,
        query: String,
        maxLength: Int = 72
    ) -> String? {
        guard maxLength > 0 else { return nil }
        let terms = SearchQuery(rawValue: query).terms.filter { !$0.isEmpty }
        guard !terms.isEmpty, let ocrText else { return nil }

        let normalized = ocrText
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        guard !normalized.isEmpty else { return nil }

        let options: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
        var earliestRange: Range<String.Index>?
        for term in terms {
            guard let range = normalized.range(of: term, options: options) else {
                return nil
            }
            if let existing = earliestRange {
                if range.lowerBound < existing.lowerBound {
                    earliestRange = range
                }
            } else {
                earliestRange = range
            }
        }

        guard let matchRange = earliestRange else { return nil }
        if normalized.count <= maxLength {
            return normalized
        }

        let matchStartOffset = normalized.distance(from: normalized.startIndex, to: matchRange.lowerBound)
        let leadingContext = min(18, maxLength / 3)
        let rawStartOffset = max(0, matchStartOffset - leadingContext)
        let maxStartOffset = max(0, normalized.count - maxLength)
        let startOffset = min(rawStartOffset, maxStartOffset)
        let endOffset = min(normalized.count, startOffset + maxLength)

        let startIndex = normalized.index(normalized.startIndex, offsetBy: startOffset)
        let endIndex = normalized.index(normalized.startIndex, offsetBy: endOffset)
        let snippet = String(normalized[startIndex..<endIndex]).trimmingCharacters(in: .whitespaces)
        let prefix = startOffset > 0 ? "…" : ""
        let suffix = endOffset < normalized.count ? "…" : ""
        return "\(prefix)\(snippet)\(suffix)"
    }
}
