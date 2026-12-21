import Foundation
import Testing
@testable import PasteItCore

@Suite("Bundle install location classification")
struct BundleInstallLocationTests {
    @Test func standardApplicationsPathsAllowLaunchAtLoginAndInPlaceUpdates() {
        let systemApps = BundleInstallLocation.classify(bundlePath: "/Applications/Paste It.app")
        #expect(systemApps == .standard)
        #expect(systemApps.supportsLaunchAtLogin)
        #expect(!systemApps.requiresMoveToApplicationsForUpdates)

        let userApps = BundleInstallLocation.classify(bundlePath: "/Users/example/Applications/Paste It.app")
        #expect(userApps == .standard)
        #expect(userApps.supportsLaunchAtLogin)
        #expect(!userApps.requiresMoveToApplicationsForUpdates)
    }

    @Test func developmentBuildsDisableLaunchAtLoginWithoutPromptingToMove() {
        let bareBinary = BundleInstallLocation.classify(bundlePath: "/tmp/repo/.build/arm64-apple-macosx/debug/PasteIt")
        #expect(bareBinary == .developmentBuild)
        #expect(!bareBinary.supportsLaunchAtLogin)
        #expect(!bareBinary.requiresMoveToApplicationsForUpdates)

        let packagedUnderBuildDir = BundleInstallLocation.classify(
            bundlePath: "/tmp/repo/.build/arm64-apple-macosx/release/Paste It.app"
        )
        #expect(packagedUnderBuildDir == .developmentBuild)
        #expect(!packagedUnderBuildDir.supportsLaunchAtLogin)
        #expect(!packagedUnderBuildDir.requiresMoveToApplicationsForUpdates)
    }

    @Test func mountedDiskImageVolumesDisableLaunchAtLoginAndRequireMoveForUpdates() {
        let dmg = BundleInstallLocation.classify(
            bundlePath: "/Volumes/Paste It 0.2.12/Paste It.app",
            isVolumeReadOnly: true,
            isVolumeEjectable: true
        )
        #expect(dmg == .diskImageVolume)
        #expect(!dmg.supportsLaunchAtLogin)
        #expect(dmg.requiresMoveToApplicationsForUpdates)

        let unknownVolumeMetadata = BundleInstallLocation.classify(
            bundlePath: "/Volumes/Paste It/Paste It.app"
        )
        #expect(unknownVolumeMetadata == .diskImageVolume)
    }

    @Test func writableNonEjectableExternalVolumesStayStandard() {
        let externalDrive = BundleInstallLocation.classify(
            bundlePath: "/Volumes/ExternalSSD/Applications/Paste It.app",
            isVolumeReadOnly: false,
            isVolumeEjectable: false
        )
        #expect(externalDrive == .standard)
        #expect(externalDrive.supportsLaunchAtLogin)
        #expect(!externalDrive.requiresMoveToApplicationsForUpdates)
    }

    @Test func gatekeeperTranslocationPathsDisableLaunchAtLoginAndRequireMoveForUpdates() {
        let translocated = BundleInstallLocation.classify(
            bundlePath: "/private/var/folders/ab/cd1234/T/AppTranslocation/11111111-2222-3333-4444-555555555555/d/Paste It.app"
        )
        #expect(translocated == .appTranslocation)
        #expect(!translocated.supportsLaunchAtLogin)
        #expect(translocated.requiresMoveToApplicationsForUpdates)
    }

    @Test func relocateAppBundleCopiesFreshInstallAndReplacesExistingBundleCleanly() throws {
        let fm = FileManager.default
        let tempRoot = fm.temporaryDirectory.appendingPathComponent(
            "pasteit-relocate-\(UUID().uuidString)",
            isDirectory: true
        )
        defer { try? fm.removeItem(at: tempRoot) }

        let dmgDir = tempRoot.appendingPathComponent("Volume", isDirectory: true)
        let appsDir = tempRoot.appendingPathComponent("Applications", isDirectory: true)
        let sourceBundle = dmgDir.appendingPathComponent("Paste It.app", isDirectory: true)
        try fm.createDirectory(
            at: sourceBundle.appendingPathComponent("Contents/MacOS", isDirectory: true),
            withIntermediateDirectories: true
        )
        try fm.createDirectory(at: appsDir, withIntermediateDirectories: true)

        let binaryFile = sourceBundle.appendingPathComponent("Contents/MacOS/PasteIt")
        try Data("v2-binary".utf8).write(to: binaryFile)

        // 1. Fresh install into empty Applications directory.
        let installedURL = try BundleInstallLocation.relocateAppBundle(
            from: sourceBundle,
            toApplicationsDirectory: appsDir
        )
        #expect(installedURL.path == appsDir.appendingPathComponent("Paste It.app").standardizedFileURL.path)
        let installedBinary = installedURL.appendingPathComponent("Contents/MacOS/PasteIt")
        #expect(try Data(contentsOf: installedBinary) == Data("v2-binary".utf8))

        // 2. Replacing an older bundle leaves no hidden staging directories behind.
        try Data("v1-old".utf8).write(to: installedBinary)
        try Data("v3-newer".utf8).write(to: binaryFile)

        let replacedURL = try BundleInstallLocation.relocateAppBundle(
            from: sourceBundle,
            toApplicationsDirectory: appsDir
        )
        #expect(try Data(contentsOf: replacedURL.appendingPathComponent("Contents/MacOS/PasteIt")) == Data("v3-newer".utf8))

        let entries = try fm.contentsOfDirectory(atPath: appsDir.path)
        #expect(entries == ["Paste It.app"])
    }

    @Test func canStartSparkleUpdaterRequiresConfiguredInteractiveAppBundle() {
        let validInfo: [String: Any] = [
            "SUFeedURL": "https://yipeng-git.github.io/paste-it/appcast.xml",
            "SUPublicEDKey": "swPHBrOCR4/Iqp0mWPDEGfz3Tml9ChoElForJ1BKPhc=",
            "CFBundleVersion": "15"
        ]
        let appsBundle = URL(fileURLWithPath: "/Applications/Paste It.app", isDirectory: true)
        let devBundle = URL(fileURLWithPath: "/tmp/repo/.build/PasteIt.app", isDirectory: true)
        let bareBinary = URL(fileURLWithPath: "/tmp/repo/.build/arm64-apple-macosx/debug/PasteIt")

        #expect(
            BundleInstallLocation.canStartSparkleUpdater(
                bundleURL: appsBundle,
                infoDictionary: validInfo,
                processName: "PasteIt",
                environment: [:],
                hasXCTestClass: false
            )
        )
        #expect(
            BundleInstallLocation.canStartSparkleUpdater(
                bundleURL: devBundle,
                infoDictionary: validInfo,
                processName: "PasteIt",
                environment: [:],
                hasXCTestClass: false
            )
        )

        #expect(
            !BundleInstallLocation.canStartSparkleUpdater(
                bundleURL: bareBinary,
                infoDictionary: validInfo,
                processName: "PasteIt",
                environment: [:],
                hasXCTestClass: false
            )
        )

        for key in ["SUFeedURL", "SUPublicEDKey", "CFBundleVersion"] {
            var missing = validInfo
            missing.removeValue(forKey: key)
            #expect(
                !BundleInstallLocation.canStartSparkleUpdater(
                    bundleURL: appsBundle,
                    infoDictionary: missing,
                    processName: "PasteIt",
                    environment: [:],
                    hasXCTestClass: false
                )
            )

            var whitespace = validInfo
            whitespace[key] = "   \n"
            #expect(
                !BundleInstallLocation.canStartSparkleUpdater(
                    bundleURL: appsBundle,
                    infoDictionary: whitespace,
                    processName: "PasteIt",
                    environment: [:],
                    hasXCTestClass: false
                )
            )
        }

        #expect(
            !BundleInstallLocation.canStartSparkleUpdater(
                bundleURL: appsBundle,
                infoDictionary: nil,
                processName: "PasteIt",
                environment: [:],
                hasXCTestClass: false
            )
        )

        for testProcess in ["swiftpm-testing-helper", "xctest"] {
            #expect(
                !BundleInstallLocation.canStartSparkleUpdater(
                    bundleURL: appsBundle,
                    infoDictionary: validInfo,
                    processName: testProcess,
                    environment: [:],
                    hasXCTestClass: false
                )
            )
        }

        for testEnv in [
            ["XCTestConfigurationFilePath": "/tmp/test.xctestconfiguration"],
            ["XCTestBundlePath": "/tmp/Test.xctest"]
        ] {
            #expect(
                !BundleInstallLocation.canStartSparkleUpdater(
                    bundleURL: appsBundle,
                    infoDictionary: validInfo,
                    processName: "PasteIt",
                    environment: testEnv,
                    hasXCTestClass: false
                )
            )
        }

        #expect(
            !BundleInstallLocation.canStartSparkleUpdater(
                bundleURL: appsBundle,
                infoDictionary: validInfo,
                processName: "PasteIt",
                environment: [:],
                hasXCTestClass: true
            )
        )
    }
}
