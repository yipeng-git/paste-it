import Foundation
import Testing
@testable import PasteItCore

@Suite("Sparkle update abort classification")
struct SparkleUpdateAbortDispositionTests {
    private let sparkleDomain = SparkleUpdateAbortDisposition.sparkleErrorDomain

    @Test func noUpdateErrorIsIgnoredBecauseNotFoundCallbackReportsIt() {
        #expect(SparkleUpdateAbortDisposition.classify(domain: sparkleDomain, code: 1001) == .ignore)
    }

    @Test func backgroundInstallLocationAndOfflineGateAbortsAreIgnoredSilently() {
        #expect(
            SparkleUpdateAbortDisposition.classify(
                domain: SparkleUpdateAbortDisposition.pasteItUpdaterGateDomain,
                code: SparkleUpdateAbortDisposition.backgroundCheckSkippedForInstallLocationCode
            ) == .ignore
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(
                domain: SparkleUpdateAbortDisposition.pasteItUpdaterGateDomain,
                code: SparkleUpdateAbortDisposition.backgroundCheckSkippedOfflineCode
            ) == .ignore
        )
    }

    @Test func userAuthorizationCancellationAndDeferralMapToDismiss() {
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: sparkleDomain, code: 4007)
                == .dismiss(result: "install_cancelled")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: sparkleDomain, code: 4008)
                == .dismiss(result: "authorize_later")
        )
    }

    @Test func sparkleFailureCodesMapToFixedBuckets() {
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: sparkleDomain, code: 1002)
                == .fail(result: "appcast_failed")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: sparkleDomain, code: 1003)
                == .fail(result: "running_from_dmg")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: sparkleDomain, code: 1005)
                == .fail(result: "running_from_dmg")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: sparkleDomain, code: 2001)
                == .fail(result: "download_failed")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: sparkleDomain, code: 3001)
                == .fail(result: "validation_failed")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: sparkleDomain, code: 4005)
                == .fail(result: "install_failed")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: sparkleDomain, code: 4)
                == .fail(result: "config_error")
        )
    }

    @Test func appcastPhaseDownloadErrorsUnwrapNestedUnderlyingErrors() {
        let offline = NSError(domain: NSURLErrorDomain, code: NSURLErrorNotConnectedToInternet)
        let innerDownload = NSError(
            domain: sparkleDomain,
            code: 2001,
            userInfo: [NSUnderlyingErrorKey: offline]
        )
        let outerAppcast = NSError(
            domain: sparkleDomain,
            code: 2001,
            userInfo: [NSUnderlyingErrorKey: innerDownload]
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(error: outerAppcast, phase: .appcast)
                == .fail(result: "appcast_offline")
        )

        #expect(
            SparkleUpdateAbortDisposition.classify(
                domain: sparkleDomain,
                code: 2001,
                phase: .appcast,
                underlyingDomain: NSURLErrorDomain,
                underlyingCode: NSURLErrorNetworkConnectionLost
            ) == .fail(result: "appcast_offline")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(
                domain: sparkleDomain,
                code: 2001,
                phase: .appcast,
                underlyingDomain: NSURLErrorDomain,
                underlyingCode: NSURLErrorCannotFindHost
            ) == .fail(result: "appcast_offline")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(
                domain: sparkleDomain,
                code: 2001,
                phase: .appcast,
                underlyingDomain: NSURLErrorDomain,
                underlyingCode: NSURLErrorTimedOut
            ) == .fail(result: "appcast_failed")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: sparkleDomain, code: 2001, phase: .appcast)
                == .fail(result: "appcast_failed")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(error: outerAppcast, phase: .download)
                == .fail(result: "download_failed")
        )
    }

    @Test func networkAndUnknownErrorsMapAppropriately() {
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: NSURLErrorDomain, code: -1009)
                == .fail(result: "network_failed")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: NSURLErrorDomain, code: -1009, phase: .appcast)
                == .fail(result: "appcast_offline")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: NSURLErrorDomain, code: NSURLErrorTimedOut, phase: .appcast)
                == .fail(result: "appcast_failed")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: "CustomDomain", code: 42)
                == .fail(result: "aborted")
        )
    }

    @Test func cycleStateDeduplicatesDownloadFailureAbortAndResetsPerCycle() {
        var state = SparkleUpdateCycleState()
        state.beginCheck()
        state.beginDownload(targetVersion: "0.2.14")
        state.recordDownloadFailure()

        let duplicate = state.dispositionForAbort(domain: sparkleDomain, code: 2001)
        #expect(duplicate.disposition == .ignore)
        #expect(duplicate.targetVersion == nil)

        state.finishCycle()
        state.beginCheck()
        let appcastFail = state.dispositionForAbort(
            domain: sparkleDomain,
            code: 2001,
            underlyingDomain: NSURLErrorDomain,
            underlyingCode: NSURLErrorNotConnectedToInternet
        )
        #expect(appcastFail.disposition == .fail(result: "appcast_offline"))
        #expect(appcastFail.targetVersion == nil)

        let secondAbort = state.dispositionForAbort(domain: sparkleDomain, code: 2001)
        #expect(secondAbort.disposition == .ignore)
    }

    @Test func offlineSkipSurvivesFinishCycleUntilReconnectConsumesIt() {
        var state = SparkleUpdateCycleState()
        state.skipBackgroundCheckOffline()
        state.finishCycle()

        #expect(state.deferredBackgroundCheckWhileOffline == true)
        #expect(state.consumeDeferredBackgroundCheckOnReconnect() == true)
        #expect(state.deferredBackgroundCheckWhileOffline == false)
        #expect(state.consumeDeferredBackgroundCheckOnReconnect() == false)

        state.skipBackgroundCheckOffline()
        state.beginCheck()
        #expect(state.deferredBackgroundCheckWhileOffline == false)
    }
}
