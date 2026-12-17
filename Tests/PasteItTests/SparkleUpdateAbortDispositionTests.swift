import Foundation
import Testing
@testable import PasteItCore

@Suite("Sparkle update abort classification")
struct SparkleUpdateAbortDispositionTests {
    private let sparkleDomain = SparkleUpdateAbortDisposition.sparkleErrorDomain

    @Test func noUpdateErrorIsIgnoredBecauseNotFoundCallbackReportsIt() {
        #expect(SparkleUpdateAbortDisposition.classify(domain: sparkleDomain, code: 1001) == .ignore)
    }

    @Test func backgroundInstallLocationGateAbortIsIgnoredSilently() {
        #expect(
            SparkleUpdateAbortDisposition.classify(
                domain: SparkleUpdateAbortDisposition.pasteItUpdaterGateDomain,
                code: SparkleUpdateAbortDisposition.backgroundCheckSkippedForInstallLocationCode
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

    @Test func networkAndUnknownErrorsMapAppropriately() {
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: NSURLErrorDomain, code: -1009)
                == .fail(result: "network_failed")
        )
        #expect(
            SparkleUpdateAbortDisposition.classify(domain: "CustomDomain", code: 42)
                == .fail(result: "aborted")
        )
    }
}
