import Foundation
import PasteItCore

extension Date {
    /// Static relative label for clip cards — computed once at render, never ticks.
    /// < 1 min → Just now; < 60 min → Nm ago; < 24 h → Nh ago; else → Nd ago.
    func pasteItCopiedLabel(relativeTo now: Date = .now) -> String {
        let elapsed = max(0, now.timeIntervalSince(self))
        if elapsed < 60 {
            return L10n.tr("time.justNow", default: "Just now")
        }
        let minutes = Int(elapsed / 60)
        if minutes < 60 {
            return L10n.tr("time.minutesAgo", default: "%lldm ago", minutes)
        }
        let hours = Int(elapsed / 3600)
        if hours < 24 {
            return L10n.tr("time.hoursAgo", default: "%lldh ago", hours)
        }
        let days = max(1, Int(elapsed / 86400))
        return L10n.tr("time.daysAgo", default: "%lldd ago", days)
    }
}
