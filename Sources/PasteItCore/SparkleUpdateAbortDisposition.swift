import Foundation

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

    public static func classify(domain: String, code: Int) -> SparkleUpdateAbortDisposition {
        if domain == pasteItUpdaterGateDomain,
           code == backgroundCheckSkippedForInstallLocationCode {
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
            return .fail(result: "network_failed")
        }

        return .fail(result: "aborted")
    }
}
