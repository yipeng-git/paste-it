import Foundation
import os

/// Locates the SwiftPM localization bundle without touching `Bundle.module`.
///
/// The generated accessor only checks the `.app` root and the compile-time `.build`
/// path. Packaged builds install `PasteIt_PasteIt.bundle` under `Contents/Resources`,
/// so that accessor traps during launch. `swift run` still places the bundle next
/// to the executable; that location stays a candidate.
public enum ModuleResourceBundle {
    public static let bundleName = "PasteIt_PasteIt"

    private static let logger = Logger(subsystem: "app.paste-it.mac", category: "localization")

    /// Search order: packaged `Contents/Resources`, beside the executable, then the bundle root.
    public static func candidateURLs(
        mainBundleURL: URL,
        resourceURL: URL?,
        executableURL: URL?
    ) -> [URL] {
        let filename = bundleName + ".bundle"
        var urls: [URL] = []
        if let resourceURL {
            urls.append(resourceURL.appendingPathComponent(filename, isDirectory: true))
        }
        if let executableURL {
            urls.append(
                executableURL
                    .deletingLastPathComponent()
                    .appendingPathComponent(filename, isDirectory: true)
            )
        }
        urls.append(mainBundleURL.appendingPathComponent(filename, isDirectory: true))
        var seen: Set<String> = []
        return urls.filter { url in
            seen.insert(url.standardizedFileURL.path).inserted
        }
    }

    /// Returns the first candidate `load` accepts.
    public static func resolve(
        candidates: [URL],
        load: (URL) -> Bundle?
    ) -> Bundle? {
        for url in candidates {
            if let bundle = load(url) {
                return bundle
            }
        }
        return nil
    }

    /// The localization bundle, or the main bundle when none of the candidates exist.
    /// Missing translations fall back to the English defaults in `L10n.tr`.
    public static func locate(
        mainBundleURL: URL = Bundle.main.bundleURL,
        resourceURL: URL? = Bundle.main.resourceURL,
        executableURL: URL? = Bundle.main.executableURL,
        load: (URL) -> Bundle? = Bundle.init(url:)
    ) -> Bundle {
        let candidates = candidateURLs(
            mainBundleURL: mainBundleURL,
            resourceURL: resourceURL,
            executableURL: executableURL
        )
        if let bundle = resolve(candidates: candidates, load: load) {
            return bundle
        }
        logger.warning(
            "Localization bundle \(bundleName, privacy: .public) was not found; using the main bundle."
        )
        return Bundle(url: mainBundleURL) ?? .main
    }
}
