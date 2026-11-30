import Foundation
import Testing
@testable import PasteItCore

@Suite("ModuleResourceBundle")
struct ModuleResourceBundleTests {
    private let appRoot = URL(fileURLWithPath: "/Applications/Paste It.app", isDirectory: true)
    private var resources: URL {
        appRoot.appendingPathComponent("Contents/Resources", isDirectory: true)
    }
    private var executable: URL {
        appRoot.appendingPathComponent("Contents/MacOS/PasteIt")
    }

    @Test
    func packagedAppLooksInResourcesBeforeTheExecutableAndBundleRoot() {
        let urls = ModuleResourceBundle.candidateURLs(
            mainBundleURL: appRoot,
            resourceURL: resources,
            executableURL: executable
        )
        #expect(urls.map(\.path) == [
            "/Applications/Paste It.app/Contents/Resources/PasteIt_PasteIt.bundle",
            "/Applications/Paste It.app/Contents/MacOS/PasteIt_PasteIt.bundle",
            "/Applications/Paste It.app/PasteIt_PasteIt.bundle",
        ])
    }

    @Test
    func commandLineLaunchLooksBesideTheExecutable() {
        let bin = URL(fileURLWithPath: "/pasteit/.build/debug/PasteIt")
        let urls = ModuleResourceBundle.candidateURLs(
            mainBundleURL: bin.deletingLastPathComponent(),
            resourceURL: nil,
            executableURL: bin
        )
        #expect(urls.map(\.path) == [
            "/pasteit/.build/debug/PasteIt_PasteIt.bundle",
        ])
    }

    @Test
    func resolveSkipsCandidatesThatDoNotLoad() {
        let missing = URL(fileURLWithPath: "/missing.bundle", isDirectory: true)
        let found = URL(fileURLWithPath: "/found.bundle", isDirectory: true)
        let marker = Bundle.main
        let resolved = ModuleResourceBundle.resolve(candidates: [missing, found]) { url in
            url == found ? marker : nil
        }
        #expect(resolved === marker)
    }

    @Test
    func resolveReturnsNilWhenNothingLoads() {
        let missing = URL(fileURLWithPath: "/missing.bundle", isDirectory: true)
        #expect(ModuleResourceBundle.resolve(candidates: [missing], load: { _ in nil }) == nil)
    }

    @Test
    func resolveOpensABundleDirectory() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("pasteit-bundle-\(UUID().uuidString)", isDirectory: true)
        let bundleURL = root.appendingPathComponent("PasteIt_PasteIt.bundle", isDirectory: true)
        try FileManager.default.createDirectory(at: bundleURL, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let resolved = ModuleResourceBundle.resolve(
            candidates: [bundleURL],
            load: Bundle.init(url:)
        )
        #expect(resolved?.bundleURL.standardizedFileURL.path == bundleURL.standardizedFileURL.path)
    }

    @Test
    func locateFallsBackToTheMainBundleWhenNoCandidateLoads() {
        let bundle = ModuleResourceBundle.locate(
            mainBundleURL: URL(fileURLWithPath: "/no/such/Paste It.app", isDirectory: true),
            resourceURL: nil,
            executableURL: nil,
            load: { _ in nil }
        )
        #expect(bundle === Bundle.main)
    }
}
