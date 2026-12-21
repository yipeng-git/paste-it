import Foundation

/// Phase of a Sparkle update cycle used to disambiguate `SUDownloadError` (2001)
/// between appcast feed fetches and actual update archive downloads.
public enum SparkleUpdateCyclePhase: Equatable, Sendable {
    case appcast
    case download
    case install
}

/// Classifies Sparkle's `updater(_:didAbortWithError:)` callback into analytics actions.
///
/// Sparkle invokes `didAbortWithError` for normal terminal states such as "already up to date"
/// (`SUNoUpdateError`) and user-cancelled authorization prompts in addition to real failures.
public enum SparkleUpdateAbortDisposition: Equatable, Sendable {
    /// Expected non-error outcome already reported by a dedicated delegate callback.
    case ignore
    /// User-initiated cancellation or deferral during update authorization.
    case dismiss(result: String)
    /// Real failure mapped to a fixed low-cardinality bucket.
    case fail(result: String)

    public static let sparkleErrorDomain = "SUSparkleErrorDomain"
    public static let pasteItUpdaterGateDomain = "app.pasteit.updater.gate"
    public static let backgroundCheckSkippedForInstallLocationCode = 1
    public static let backgroundCheckSkippedOfflineCode = 2

    private static let offlineURLErrorCodes: Set<Int> = [
        -1009, // NSURLErrorNotConnectedToInternet
        -1020, // NSURLErrorDataNotAllowed
        -1018, // NSURLErrorInternationalRoamingOff
        -1005, // NSURLErrorNetworkConnectionLost
        -1003, // NSURLErrorCannotFindHost
        -1006  // NSURLErrorDNSLookupFailed
    ]

    /// Walks `NSUnderlyingErrorKey` (up to depth 8) to unwrap Sparkle's nested wrappers.
    ///
    /// Returns the first underlying error outside `SUSparkleErrorDomain`, or the deepest
    /// nested error if all stay within `SUSparkleErrorDomain`. Returns `nil` when there is
    /// no underlying error.
    public static func deepestUnderlyingError(from error: NSError) -> (domain: String, code: Int)? {
        var current = error
        var deepestSparkle: (domain: String, code: Int)?
        for _ in 0..<8 {
            guard let next = current.userInfo[NSUnderlyingErrorKey] as? NSError else {
                break
            }
            if next.domain != sparkleErrorDomain {
                return (domain: next.domain, code: next.code)
            }
            deepestSparkle = (domain: next.domain, code: next.code)
            current = next
        }
        return deepestSparkle
    }

    public static func isOfflineNetworkError(domain: String, code: Int) -> Bool {
        domain == NSURLErrorDomain && offlineURLErrorCodes.contains(code)
    }

    public static func classify(
        error: NSError,
        phase: SparkleUpdateCyclePhase = .download
    ) -> SparkleUpdateAbortDisposition {
        let underlying = deepestUnderlyingError(from: error)
        return classify(
            domain: error.domain,
            code: error.code,
            phase: phase,
            underlyingDomain: underlying?.domain,
            underlyingCode: underlying?.code
        )
    }

    public static func classify(
        domain: String,
        code: Int,
        phase: SparkleUpdateCyclePhase = .download,
        underlyingDomain: String? = nil,
        underlyingCode: Int? = nil
    ) -> SparkleUpdateAbortDisposition {
        if domain == pasteItUpdaterGateDomain,
           code == backgroundCheckSkippedForInstallLocationCode || code == backgroundCheckSkippedOfflineCode {
            return .ignore
        }
        if domain == sparkleErrorDomain {
            switch code {
            case 1001:
                // SUNoUpdateError: already emitted by `updaterDidNotFindUpdate` as not_found/no_update.
                return .ignore
            case 4007:
                // SUInstallationCanceledError
                return .dismiss(result: "install_cancelled")
            case 4008:
                // SUInstallationAuthorizeLaterError
                return .dismiss(result: "authorize_later")
            case 1000, 1002, 1004, 1007:
                return .fail(result: "appcast_failed")
            case 1003, 1005:
                // SURunningFromDiskImageError / SURunningTranslocated
                return .fail(result: "running_from_dmg")
            case 2000, 2001:
                if phase == .appcast {
                    if let underlyingDomain,
                       let underlyingCode,
                       isOfflineNetworkError(domain: underlyingDomain, code: underlyingCode) {
                        return .fail(result: "appcast_offline")
                    }
                    return .fail(result: "appcast_failed")
                }
                return .fail(result: "download_failed")
            case 3000, 3001, 3002:
                return .fail(result: "validation_failed")
            case 4000...4006, 4009, 4010, 4012:
                return .fail(result: "install_failed")
            case 1...7, 5000:
                return .fail(result: "config_error")
            default:
                return .fail(result: "aborted")
            }
        }

        if domain == NSURLErrorDomain {
            if phase == .appcast {
                if isOfflineNetworkError(domain: domain, code: code) {
                    return .fail(result: "appcast_offline")
                }
                return .fail(result: "appcast_failed")
            }
            return .fail(result: "network_failed")
        }

        return .fail(result: "aborted")
    }
}

/// Tracks the in-flight Sparkle update cycle phase, deduplicates archive download failure
/// aborts, and remembers whether a background check was deferred while offline.
public struct SparkleUpdateCycleState: Equatable, Sendable {
    public private(set) var phase: SparkleUpdateCyclePhase = .appcast
    public private(set) var didReportFailure = false
    public private(set) var downloadTargetVersion: String?
    public private(set) var deferredBackgroundCheckWhileOffline = false

    public init() {}

    public mutating func beginCheck() {
        phase = .appcast
        didReportFailure = false
        downloadTargetVersion = nil
        deferredBackgroundCheckWhileOffline = false
    }

    public mutating func skipBackgroundCheckOffline() {
        deferredBackgroundCheckWhileOffline = true
    }

    public mutating func consumeDeferredBackgroundCheckOnReconnect() -> Bool {
        guard deferredBackgroundCheckWhileOffline else { return false }
        deferredBackgroundCheckWhileOffline = false
        return true
    }

    public mutating func beginDownload(targetVersion: String) {
        phase = .download
        downloadTargetVersion = targetVersion
    }

    public mutating func beginInstall() {
        phase = .install
    }

    public mutating func recordDownloadFailure() {
        didReportFailure = true
    }

    public mutating func dispositionForAbort(
        domain: String,
        code: Int,
        underlyingDomain: String? = nil,
        underlyingCode: Int? = nil
    ) -> (disposition: SparkleUpdateAbortDisposition, targetVersion: String?) {
        let disposition = SparkleUpdateAbortDisposition.classify(
            domain: domain,
            code: code,
            phase: phase,
            underlyingDomain: underlyingDomain,
            underlyingCode: underlyingCode
        )
        switch disposition {
        case .fail:
            if didReportFailure {
                return (.ignore, nil)
            }
            didReportFailure = true
            let target = phase == .download ? downloadTargetVersion : nil
            return (disposition, target)
        case .ignore, .dismiss:
            return (disposition, nil)
        }
    }

    /// Resets per-cycle state. Preserves `deferredBackgroundCheckWhileOffline` because
    /// Sparkle invokes `didFinishUpdateCycleFor` right after `mayPerform` throws our gate error.
    public mutating func finishCycle() {
        phase = .appcast
        didReportFailure = false
        downloadTargetVersion = nil
    }
}
