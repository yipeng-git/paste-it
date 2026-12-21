import Foundation
import PasteItCore
import PostHog

/// Anonymous product analytics (PostHog). Never send clipboard contents here.
///
/// Event catalog and privacy disclosure: `AnalyticsCatalog` and `docs/analytics.md`.
@MainActor
enum Analytics {
    private static let firstOpenUTCKey = "analyticsFirstOpenUTC"
    private static let installTrackedKey = "analyticsInstallTracked"
    private static var didSetup = false

    /// Active timeline panel session (P0). Reset on `panel_closed`.
    private static var panelSession = PanelSessionTracker()

    /// Active Paste Stack session. Flushed as one `paste_stack_session` on close (quota-friendly).
    private static var pasteStackSession: PasteStackSession?

    /// Call once at launch. No-ops when the project token is missing or analytics is disabled.
    static func start(enabled: Bool) {
        guard !didSetup else {
            setEnabled(enabled)
            return
        }

        let token = projectToken()
        guard !token.isEmpty else {
            #if DEBUG
            print("[Analytics] PostHog token missing — set Secrets/posthog.env or POSTHOG_PROJECT_TOKEN, then rebuild the .app")
            #endif
            return
        }

        let config = PostHogConfig(projectToken: token, host: projectHost())
        config.captureApplicationLifecycleEvents = false
        config.captureScreenViews = false
        config.optOut = !enabled
        PostHogSDK.shared.setup(config)
        PostHogSDK.shared.register(baseProperties())
        didSetup = true

        guard enabled else { return }
        trackInstallIfNeeded()
        capture("app_open")
    }

    static func stop() {
        guard didSetup, isEnabled else { return }
        if panelSession.isOpen {
            endPanelSession(reason: .appDeactivate)
        }
        endPasteStackSession()
        capture("app_exit")
        PostHogSDK.shared.flush()
    }

    static func setEnabled(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: "analyticsEnabled")
        guard didSetup else { return }
        if enabled {
            PostHogSDK.shared.optIn()
            trackInstallIfNeeded()
            capture("app_open")
        } else {
            PostHogSDK.shared.optOut()
        }
    }

    static func capture(_ event: String, properties: [String: Any]? = nil) {
        guard didSetup, isEnabled else { return }
        if let properties {
            PostHogSDK.shared.capture(event, properties: properties)
        } else {
            PostHogSDK.shared.capture(event)
        }
    }

    static func pageView(_ pageName: String, properties: [String: Any]? = nil) {
        var payload = properties ?? [:]
        payload["page_name"] = pageName
        capture("pageview", properties: payload)
    }

    static func click(_ elementName: String, properties: [String: Any]? = nil) {
        var payload = properties ?? [:]
        payload["element_name"] = elementName
        capture("click", properties: payload)
    }

    // MARK: - P0: Onboarding

    static func onboardingStarted(source: String) {
        capture("onboarding_started", properties: ["source": source])
    }

    static func onboardingStepViewed(step: String) {
        capture("onboarding_step_viewed", properties: ["step": step])
    }

    static func onboardingCompleted(
        outcome: String,
        lastStep: String,
        metadata: [String: Any]? = nil
    ) {
        var properties: [String: Any] = [
            "outcome": outcome,
            "last_step": lastStep
        ]
        if let metadata {
            for (key, value) in metadata {
                properties[key] = value
            }
        }
        capture("onboarding_completed", properties: properties)
    }

    // MARK: - P0: Panel session

    static var isPanelSessionOpen: Bool { panelSession.isOpen }

    static func beginPanelSession(source: String, historyCount: Int) {
        let sessionID = UUID().uuidString
        guard panelSession.begin(sessionID: sessionID, source: source, openedAt: Date()) else { return }
        capture(
            "panel_opened",
            properties: [
                "source": source,
                "history_count_bucket": Buckets.historyCount(historyCount),
                "session_id": sessionID
            ]
        )
    }

    static func endPanelSession(reason: PanelCloseReason = .appDeactivate) {
        guard let outcome = panelSession.end(reason: reason, closedAt: Date()) else {
            return
        }
        let closed = outcome.closed
        let summary = outcome.summary

        capture(
            "panel_closed",
            properties: [
                "duration_ms_bucket": Buckets.durationMS(closed.durationMS),
                "did_stage": closed.didStage,
                "close_reason": closed.closeReason.rawValue,
                "did_preview": closed.didPreview,
                "did_click_card": closed.didClickCard,
                "session_id": closed.sessionID
            ]
        )
        capture(
            "session_summary",
            properties: [
                "opens": summary.opens,
                "stages": summary.stages,
                "searches": summary.searches,
                "search_had_zero_results": summary.searchHadZeroResults,
                "previews": summary.previews,
                "edits_started": summary.editsStarted,
                "edits_saved": summary.editsSaved,
                "session_id": summary.sessionID
            ]
        )
    }

    /// Debounced typed search during an open panel. In-memory only until `session_summary`.
    static func notePanelSearch(resultCount: Int) {
        panelSession.noteSearch(resultCount: resultCount)
    }

    static func notePanelCardClick() {
        panelSession.noteCardClick()
    }

    static func notePanelPreview() {
        panelSession.notePreview()
    }

    static func notePanelEditStarted() {
        panelSession.noteEditStarted()
    }

    static func notePanelEditSaved() {
        panelSession.noteEditSaved()
    }

    // MARK: - Paste Stack (one event per open→close)

    static func beginPasteStackSession(direction: String) {
        pasteStackSession = PasteStackSession(
            openedAt: Date(),
            direction: direction,
            accessibilityTrustedAtOpen: SystemPasteSynthesizer.isAccessibilityTrusted
        )
    }

    static func notePasteStackCollected(count: Int) {
        guard var session = pasteStackSession else { return }
        session.maxCollected = max(session.maxCollected, count)
        pasteStackSession = session
    }

    static func notePasteStackPasteNext(success: Bool, failReason: String?) {
        guard var session = pasteStackSession else { return }
        session.pasteNextAttempts += 1
        if success {
            session.pasteNextSuccesses += 1
        } else if let failReason {
            session.lastFailReason = failReason
            if failReason == "empty" {
                session.emptyPasteNextCount += 1
            } else if failReason == "accessibility" {
                session.pasteNextWithoutAccessibility += 1
            }
        }
        pasteStackSession = session
    }

    /// ⌃⌘V paste-without-formatting (system clipboard → plain → synthesized ⌘V).
    static func plainPaste(success: Bool, failReason: String?) {
        var props: [String: Any] = [
            "success": success
        ]
        if let failReason {
            props["fail_reason"] = failReason
        }
        capture("plain_paste", properties: props)
    }

    static func endPasteStackSession() {
        guard let session = pasteStackSession, let openedAt = session.openedAt else {
            pasteStackSession = nil
            return
        }
        let durationMS = Int(Date().timeIntervalSince(openedAt) * 1000)
        var props: [String: Any] = [
            "direction": session.direction,
            "duration_ms_bucket": Buckets.durationMS(durationMS),
            "collected_count_bucket": Buckets.stackCollected(session.maxCollected),
            "paste_next_count": session.pasteNextSuccesses,
            "paste_next_attempts": session.pasteNextAttempts,
            "empty_paste_next_count": session.emptyPasteNextCount,
            "paste_next_without_ax": session.pasteNextWithoutAccessibility,
            "accessibility_trusted_at_open": session.accessibilityTrustedAtOpen,
            "accessibility_trusted_at_close": SystemPasteSynthesizer.isAccessibilityTrusted
        ]
        if let reason = session.lastFailReason {
            props["last_fail_reason"] = reason
        }
        capture("paste_stack_session", properties: props)
        pasteStackSession = nil
    }

    // MARK: - P0: Stage

    static func clipStaged(
        mode: String,
        trigger: String,
        clipType: String,
        tab: String,
        ageBucket: String
    ) {
        panelSession.noteStage()
        var props: [String: Any] = [
            "mode": mode,
            "trigger": trigger,
            "clip_type": clipType,
            "tab": tab,
            "age_bucket": ageBucket
        ]
        if let sessionID = panelSession.sessionID {
            props["session_id"] = sessionID
        }
        capture("clip_staged", properties: props)
    }

    // MARK: - P0: Updates

    static func updateInteraction(
        action: String,
        source: String,
        fromVersion: String,
        toVersion: String? = nil,
        result: String? = nil
    ) {
        var props: [String: Any] = [
            "action": action,
            "source": source,
            "from_version": fromVersion
        ]
        if let toVersion { props["to_version"] = toVersion }
        if let result { props["result"] = result }
        capture("update_interaction", properties: props)
    }

    // MARK: - Buckets (fixed cardinality)

    enum Buckets {
        static func historyCount(_ count: Int) -> String {
            switch count {
            case 0: return "0"
            case 1...10: return "1-10"
            case 11...50: return "11-50"
            case 51...200: return "51-200"
            default: return "200+"
            }
        }

        static func durationMS(_ ms: Int) -> String {
            switch ms {
            case ..<1_000: return "<1s"
            case ..<3_000: return "1-3s"
            case ..<10_000: return "3-10s"
            case ..<30_000: return "10-30s"
            case ..<60_000: return "30-60s"
            default: return "60s+"
            }
        }

        static func age(since date: Date, now: Date = Date()) -> String {
            let seconds = now.timeIntervalSince(date)
            switch seconds {
            case ..<60: return "<1m"
            case ..<3_600: return "<1h"
            case ..<86_400: return "<1d"
            case ..<604_800: return "<1w"
            default: return "older"
            }
        }

        static func stackCollected(_ count: Int) -> String {
            switch count {
            case 0: return "0"
            case 1...3: return "1-3"
            case 4...10: return "4-10"
            default: return "11+"
            }
        }
    }

    // MARK: - Private

    private struct PasteStackSession {
        var openedAt: Date?
        var direction: String
        var accessibilityTrustedAtOpen: Bool
        var maxCollected = 0
        var pasteNextAttempts = 0
        var pasteNextSuccesses = 0
        var emptyPasteNextCount = 0
        var pasteNextWithoutAccessibility = 0
        var lastFailReason: String?
    }

    private static var isEnabled: Bool {
        if UserDefaults.standard.object(forKey: "analyticsEnabled") == nil {
            return true
        }
        return UserDefaults.standard.bool(forKey: "analyticsEnabled")
    }

    private static func projectToken() -> String {
        let raw = Bundle.main.object(forInfoDictionaryKey: "PostHogProjectToken") as? String ?? ""
        return raw.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func projectHost() -> String {
        let raw = Bundle.main.object(forInfoDictionaryKey: "PostHogHost") as? String ?? ""
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "https://us.i.posthog.com" : trimmed
    }

    private static func baseProperties() -> [String: Any] {
        let info = Bundle.main.infoDictionary
        let shortVersion = info?["CFBundleShortVersionString"] as? String ?? "0.0.0"
        let buildVersion = info?["CFBundleVersion"] as? String ?? "0"
        let os = ProcessInfo.processInfo.operatingSystemVersion
        let osVersion = "\(os.majorVersion).\(os.minorVersion).\(os.patchVersion)"

        return [
            "app_name": "Paste It",
            "app_version": shortVersion,
            "app_build": buildVersion,
            "platform": "macos",
            "os": "macOS",
            "os_version": osVersion,
            "first_open_utc": firstOpenUTC(),
            "preferred_language": Locale.preferredLanguages.first ?? Locale.current.identifier,
            "system_locale": Locale.current.identifier,
            "$app_name": "Paste It",
            "$app_version": shortVersion,
            "$os": "macOS",
            "$os_version": "macOS \(os.majorVersion)"
        ]
    }

    private static func firstOpenUTC() -> String {
        let defaults = UserDefaults.standard
        if let existing = defaults.string(forKey: firstOpenUTCKey), !existing.isEmpty {
            return existing
        }
        let value = ISO8601DateFormatter().string(from: Date())
        defaults.set(value, forKey: firstOpenUTCKey)
        return value
    }

    private static func trackInstallIfNeeded() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: installTrackedKey) else { return }
        capture("app_install", properties: ["install_utc": firstOpenUTC()])
        defaults.set(true, forKey: installTrackedKey)
    }
}
