import Foundation
import Testing
import PasteItCore
@testable import PasteIt

@Suite("Russian localization bundle")
struct LocalizationBundleTests {
    private static func locateResourceBundle() throws -> Bundle {
        let bundleName = ModuleResourceBundle.bundleName + ".bundle"
        let bundleDir = URL(fileURLWithPath: #filePath)
        // Walk up from the test binary's directory and Bundle.allBundles to find PasteIt_PasteIt.bundle.
        var candidates: [URL] = []
        for loaded in Bundle.allBundles {
            let parent = loaded.bundleURL.deletingLastPathComponent()
            candidates.append(parent.appendingPathComponent(bundleName, isDirectory: true))
            if let resourceURL = loaded.resourceURL {
                candidates.append(resourceURL.appendingPathComponent(bundleName, isDirectory: true))
            }
        }
        // Fallback: check SwiftPM default executable sibling.
        let repoRoot = bundleDir
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        candidates.append(
            repoRoot.appendingPathComponent(".build/debug/\(bundleName)", isDirectory: true)
        )
        candidates.append(
            repoRoot.appendingPathComponent(".build/arm64-apple-macosx/debug/\(bundleName)", isDirectory: true)
        )
        if let resolved = ModuleResourceBundle.resolve(candidates: candidates, load: Bundle.init(url:)) {
            return resolved
        }
        throw CocoaError(.fileNoSuchFile, userInfo: [NSFilePathErrorKey: bundleName])
    }

    private static func loadStrings(bundle: Bundle, localization: String) throws -> [String: String] {
        let url = try #require(
            bundle.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: localization)
        )
        let data = try Data(contentsOf: url)
        let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        return try #require(plist as? [String: String])
    }

    private static func placeholders(in value: String) -> [String] {
        let regex = try! NSRegularExpression(pattern: #"%(?:\d+\$)?(?:ll|l)?[@dfs]|%%"#)
        let range = NSRange(value.startIndex..<value.endIndex, in: value)
        return regex.matches(in: value, range: range).map { match in
            String(value[Range(match.range, in: value)!])
        }.sorted()
    }

    @Test
    func russianBundleExistsAndResolvesRepresentativeKeys() throws {
        let resourceBundle = try Self.locateResourceBundle()
        let ruURL = try #require(resourceBundle.url(forResource: "ru", withExtension: "lproj"))
        let ruBundle = try #require(Bundle(url: ruURL))

        let representativeKeys: [(key: String, english: String)] = [
            ("tab.default", "Default"),
            ("tab.pinned", "Pinned"),
            ("settings.tab.general", "General"),
            ("stack.open", "Open Paste Stack"),
            ("action.enablePaste", "Enable Direct Paste"),
            ("removal.undoShort", "Undo"),
        ]

        for entry in representativeKeys {
            let value = ruBundle.localizedString(forKey: entry.key, value: entry.english, table: nil)
            #expect(!value.isEmpty, "Expected non-empty Russian string for \(entry.key)")
            #expect(value != entry.english, "Expected Russian translation (not English fallback) for \(entry.key)")
        }
    }

    @Test
    func russianCoversAllEnglishKeysWithMatchingPlaceholders() throws {
        let resourceBundle = try Self.locateResourceBundle()
        let en = try Self.loadStrings(bundle: resourceBundle, localization: "en")
        let ru = try Self.loadStrings(bundle: resourceBundle, localization: "ru")

        #expect(!en.isEmpty)
        let missing = Set(en.keys).subtracting(ru.keys)
        #expect(missing.isEmpty, "Missing Russian keys: \(missing.sorted())")

        for (key, enValue) in en {
            guard let ruValue = ru[key] else { continue }
            #expect(
                Self.placeholders(in: enValue) == Self.placeholders(in: ruValue),
                "Placeholder mismatch for \(key): en=\(enValue) ru=\(ruValue)"
            )
        }
    }
}
