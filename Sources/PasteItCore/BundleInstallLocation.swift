import Foundation

/// Classifies where the running `.app` bundle resides so launch-at-login and
/// in-place Sparkle updates can be gated safely when launched from a mounted
/// `.dmg` volume or Gatekeeper App Translocation path.
public enum BundleInstallLocation: Equatable, Sendable {
    /// Normal installed `.app` bundle (for example `/Applications/Paste It.app` or `~/Applications/Paste It.app`).
    case standard
    /// Bare executable or `.app` inside a SwiftPM / build output directory (`/.build/`).
    case developmentBuild
    /// Mounted read-only or ejectable disk image volume under `/Volumes/...`.
    case diskImageVolume
    /// Gatekeeper quarantine translocation path (`.../AppTranslocation/<UUID>/d/Paste It.app`).
    case appTranslocation

    public static var current: BundleInstallLocation {
        classify(bundleURL: Bundle.main.bundleURL)
    }

    public static func classify(bundleURL: URL) -> BundleInstallLocation {
        let standardized = bundleURL.standardizedFileURL
        let values = try? standardized.resourceValues(forKeys: [.volumeIsReadOnlyKey, .volumeIsEjectableKey])
        return classify(
            bundlePath: standardized.path,
            pathExtension: standardized.pathExtension,
            isVolumeReadOnly: values?.volumeIsReadOnly,
            isVolumeEjectable: values?.volumeIsEjectable
        )
    }

    public static func classify(
        bundlePath: String,
        pathExtension: String? = nil,
        isVolumeReadOnly: Bool? = nil,
        isVolumeEjectable: Bool? = nil
    ) -> BundleInstallLocation {
        let ext = pathExtension ?? URL(fileURLWithPath: bundlePath).pathExtension
        guard ext.lowercased() == "app" else {
            return .developmentBuild
        }

        let normalized = (bundlePath as NSString).standardizingPath
        if normalized.contains("/.build/") {
            return .developmentBuild
        }
        if normalized.contains("/AppTranslocation/") {
            return .appTranslocation
        }
        if normalized.hasPrefix("/Volumes/") {
            // Keep non-ejectable, writable external SSD installs working as normal installs.
            if isVolumeReadOnly == false && isVolumeEjectable == false {
                return .standard
            }
            return .diskImageVolume
        }
        return .standard
    }

    /// Whether `SMAppService.mainApp` login-item registration is safe for this bundle path.
    public var supportsLaunchAtLogin: Bool {
        self == .standard
    }

    /// Whether in-place Sparkle self-updates cannot replace this bundle (`running_from_dmg` / translocated).
    public var requiresMoveToApplicationsForUpdates: Bool {
        switch self {
        case .diskImageVolume, .appTranslocation:
            return true
        case .standard, .developmentBuild:
            return false
        }
    }

    /// Whether the current host process is an interactive `.app` bundle configured for Sparkle.
    ///
    /// Returns `false` inside test runners (`swiftpm-testing-helper`, `xctest`, Xcode test hosts)
    /// and unbundled executables (`swift run PasteIt`) where `SPUStandardUpdaterController` would
    /// fail startup and asynchronously block the main thread with a modal `NSAlert`.
    public static func canStartSparkleUpdater(
        bundleURL: URL = Bundle.main.bundleURL,
        infoDictionary: [String: Any]? = Bundle.main.infoDictionary,
        processName: String = ProcessInfo.processInfo.processName,
        environment: [String: String] = ProcessInfo.processInfo.environment,
        hasXCTestClass: Bool = NSClassFromString("XCTestCase") != nil
    ) -> Bool {
        if hasXCTestClass
            || environment["XCTestConfigurationFilePath"] != nil
            || environment["XCTestBundlePath"] != nil {
            return false
        }
        let lowerName = processName.lowercased()
        if lowerName == "swiftpm-testing-helper" || lowerName == "xctest" {
            return false
        }
        guard bundleURL.pathExtension.lowercased() == "app" else {
            return false
        }
        func hasNonEmptyString(_ key: String) -> Bool {
            guard let value = infoDictionary?[key] as? String else { return false }
            return !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        return hasNonEmptyString("SUFeedURL")
            && hasNonEmptyString("SUPublicEDKey")
            && hasNonEmptyString("CFBundleVersion")
    }

    /// Atomically copies `sourceBundleURL` into `applicationsDirectoryURL` via a sibling
    /// staging bundle (trashing any older bundle rather than overwriting Mach-O files in place)
    /// and clears `com.apple.quarantine` so Gatekeeper does not re-translocate on relaunch.
    public static func relocateAppBundle(
        from sourceBundleURL: URL,
        toApplicationsDirectory applicationsDirectoryURL: URL = URL(
            fileURLWithPath: "/Applications",
            isDirectory: true
        ),
        bundleFolderName: String? = nil
    ) throws -> URL {
        let fileManager = FileManager.default
        let standardizedSource = sourceBundleURL.standardizedFileURL
        let targetName = bundleFolderName ?? standardizedSource.lastPathComponent
        let destinationURL = applicationsDirectoryURL
            .appendingPathComponent(targetName, isDirectory: true)
            .standardizedFileURL

        guard standardizedSource.path != destinationURL.path else {
            return destinationURL
        }

        let stagingURL = applicationsDirectoryURL.appendingPathComponent(
            ".\(targetName).install-\(UUID().uuidString)",
            isDirectory: true
        )
        do {
            try fileManager.copyItem(at: standardizedSource, to: stagingURL)
        } catch {
            try? fileManager.removeItem(at: stagingURL)
            throw error
        }

        do {
            if fileManager.fileExists(atPath: destinationURL.path) {
                do {
                    try fileManager.trashItem(at: destinationURL, resultingItemURL: nil)
                } catch {
                    try fileManager.removeItem(at: destinationURL)
                }
            }
            try fileManager.moveItem(at: stagingURL, to: destinationURL)
        } catch {
            try? fileManager.removeItem(at: stagingURL)
            throw error
        }

        clearQuarantineExtendedAttribute(at: destinationURL)
        return destinationURL
    }

    private static func clearQuarantineExtendedAttribute(at url: URL) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/xattr")
        process.arguments = ["-dr", "com.apple.quarantine", url.path]
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try? process.run()
        process.waitUntilExit()
    }
}
