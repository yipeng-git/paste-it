import AppKit
import Foundation

/// Extracts plain strings and normalized RTF from HTML / RTF / RTFD clipboard payloads (AppKit).
public enum RichPlainText: Sendable {
    public static func extract(htmlText: String?, rtfData: Data?, rtfdData: Data? = nil) -> String {
        attributedString(
            htmlText: htmlText,
            rtfData: rtfData,
            rtfdData: rtfdData,
            fallbackPlainText: ""
        )
        .string
        .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Converts flat-RTFD (`com.apple.flat-rtfd`) data into plain text and standard RTF data when possible.
    public static func extractFromRTFD(_ rtfdData: Data) -> (plainText: String, rtfData: Data?)? {
        guard !rtfdData.isEmpty,
              let attributed = try? NSAttributedString(
                data: rtfdData,
                options: [.documentType: NSAttributedString.DocumentType.rtfd],
                documentAttributes: nil
              ),
              attributed.length > 0 else {
            return nil
        }
        let plain = attributed.string
            .replacingOccurrences(of: "\u{FFFC}", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let rtf = try? attributed.data(
            from: NSRange(location: 0, length: attributed.length),
            documentAttributes: [.documentType: NSAttributedString.DocumentType.rtf]
        )
        guard !plain.isEmpty || (rtf?.isEmpty == false) else { return nil }
        return (plain, rtf)
    }

    /// Loads rich text from a staged `.rtfd` or `.rtf` URL materialized by Universal Clipboard.
    public static func extractFromRichTextURL(_ url: URL) -> (plainText: String, rtfData: Data?)? {
        guard url.isFileURL else { return nil }
        let ext = url.pathExtension.lowercased()
        guard ext == "rtfd" || ext == "rtf" else { return nil }
        guard let attributed = try? NSAttributedString(
            url: url,
            options: [:],
            documentAttributes: nil
        ),
        attributed.length > 0 else {
            return nil
        }
        let plain = attributed.string
            .replacingOccurrences(of: "\u{FFFC}", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let rtf = try? attributed.data(
            from: NSRange(location: 0, length: attributed.length),
            documentAttributes: [.documentType: NSAttributedString.DocumentType.rtf]
        )
        guard !plain.isEmpty || (rtf?.isEmpty == false) else { return nil }
        return (plain, rtf)
    }

    public static func attributedString(
        htmlText: String?,
        rtfData: Data?,
        rtfdData: Data? = nil,
        fallbackPlainText: String,
        fontSize: CGFloat = 15
    ) -> NSAttributedString {
        if let rtfdData,
           let attributed = try? NSAttributedString(
            data: rtfdData,
            options: [.documentType: NSAttributedString.DocumentType.rtfd],
            documentAttributes: nil
           ),
           attributed.length > 0 {
            return attributed
        }

        if let rtfData,
           let attributed = try? NSAttributedString(
            data: rtfData,
            options: [.documentType: NSAttributedString.DocumentType.rtf],
            documentAttributes: nil
           ),
           attributed.length > 0 {
            return attributed
        }

        if let htmlText,
           let data = htmlText.data(using: .utf8) ?? htmlText.data(using: .utf16),
           let attributed = try? NSAttributedString(
            data: data,
            options: [
                .documentType: NSAttributedString.DocumentType.html,
                .characterEncoding: String.Encoding.utf8.rawValue
            ],
            documentAttributes: nil
           ),
           attributed.length > 0 {
            return attributed
        }

        return NSAttributedString(
            string: fallbackPlainText,
            attributes: [
                .font: NSFont.systemFont(ofSize: fontSize),
                .foregroundColor: NSColor.labelColor
            ]
        )
    }
}
