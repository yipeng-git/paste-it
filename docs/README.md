# Paste It (macOS) Documentation

Documentation is organized into three tiers by **lifecycle and audience** so readers and coding agents always know what reflects current `main` behavior versus historical context.

## 1. Evergreen Reference (`docs/`)

Living specifications that **must stay in sync with `main`**. Several paths below are external contracts (app UI links, Sparkle `SUFeedURL`, release scripts, and website legal pages) — **do not rename or move them**.

| File | Purpose | External Contract |
| --- | --- | --- |
| [`mcp.md`](mcp.md) | Local read-only HTTP MCP server setup, tools, and boundaries | Linked from `README*.md` and [`AGENTS.md`](../AGENTS.md) |
| [`analytics.md`](analytics.md) | Public anonymous analytics catalog (mirrors `AnalyticsCatalog`) | Linked from in-app Settings, website `/privacy`, and `README*.md` |
| [`mac-packaging.md`](mac-packaging.md) | Developer ID signing, notarization, and DMG packaging | Referenced by [`scripts/package-release.sh`](../scripts/package-release.sh) and `README*.md` |
| [`mac-updates.md`](mac-updates.md) | Sparkle 2 update flow, `CFBundleVersion` rules, and release pipeline | Referenced by [`scripts/release.sh`](../scripts/release.sh) and `README*.md` |
| [`appcast.xml`](appcast.xml) | Sparkle update feed served via GitHub Pages (`/docs` + `.nojekyll`) | Polled by `Info.plist` `SUFeedURL` |
| [`screenshots/paste-it-history-panel.png`](screenshots/paste-it-history-panel.png) | Primary timeline screenshot (+ localized `paste-it-history-panel-<lang>.png` variants) | Embedded in `README*.md` |

## 2. Internal Operations & Active Backlog (`docs/ops/`)

Working guides and current product backlog maintained by project maintainers:

- [`ops/roadmap.md`](ops/roadmap.md) — Active UX improvement backlog (`UX-01`–`UX-13`) and verification criteria.
- [`ops/analytics-dashboard.md`](ops/analytics-dashboard.md) — PostHog KPI definitions, funnel rules, and insight recipes.
- [`ops/design-custom-shortcuts.md`](ops/design-custom-shortcuts.md) — Technical design for customizable global shortcuts (UX-11 / Issue #6).
- [`ops/design-direct-search.md`](ops/design-direct-search.md) — Technical design for IME-safe direct type-to-search and empty-result recovery (UX-07).

## 3. Frozen Archive (`docs/archive/`)

Point-in-time technical research, design spikes, and validation records (`YYYY-MM-<topic>.md`).

> **Archive policy:** Files in `archive/` are **immutable historical snapshots**. They are not updated when product behavior evolves; coding agents should skip `archive/` unless investigating historical decisions. Ephemeral QA screenshots and marketing plans are excluded from this repository.
