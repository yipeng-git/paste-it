# Analytics disclosure

Paste It may send **anonymous product analytics** to [PostHog](https://posthog.com) to improve the app. Analytics is **on by default** and can be turned off in **Settings → Privacy**.

This document is the public catalog of what is collected. The same list is shown in-app under **Settings → Privacy → What we collect**, and is defined in code as `AnalyticsCatalog`.

## Principles

- **No clipboard contents** — never text, HTML, RTF, previews, OCR, images, file bytes, or local paths.
- **No search strings** — only that a search happened during a panel session (count), never the query.
- **No accounts** — anonymous device ID from the PostHog SDK; we do not call `identify` with a user id.
- **Opt out anytime** — disabling analytics stops further events (`optOut`).

Official builds inject a PostHog project token at package time (`Secrets/posthog.env`). Builds without a token send nothing.

## Common properties (every event)

Registered via PostHog `register`:

| Property | Meaning |
| --- | --- |
| `app_name` / `$app_name` | `"Paste It"` |
| `app_version` / `$app_version` | Marketing version |
| `app_build` | Build number |
| `platform` | `"macos"` |
| `os` / `$os` | `"macOS"` |
| `os_version` / `$os_version` | OS version |
| `first_open_utc` | First analytics-enabled open (ISO8601) |
| `preferred_language` | macOS preferred language list (first entry), e.g. `zh-Hans-CN`, `en-US` |
| `system_locale` | macOS current locale identifier, e.g. `zh_CN`, `en_US` |

The PostHog SDK may also attach its own library/device fields (including `$locale`, which is only a 2-letter language code such as `en` — prefer `preferred_language` for analytics).

## Lifecycle events

| Event | When | Properties |
| --- | --- | --- |
| `app_install` | First analytics-enabled run on this Mac | `install_utc` |
| `app_open` | Launch, or analytics re-enabled | — |
| `app_exit` | Clean quit | — |

## Product events (P0)

| Event | When | Properties (metadata only) |
| --- | --- | --- |
| `onboarding_started` | Tutorial opens | `source`: `first_launch` \| `update` \| `settings` |
| `onboarding_step_viewed` | Tutorial step shown | `step`: `try_copy` \| `open_timeline` \| `paste_clip` \| `grant_accessibility` \| `manual_paste_fallback` \| `completed` (or legacy `capture` \| `paste` \| `browse` \| `organize` \| `stack` for Guide / What's New) |
| `onboarding_completed` | Finish / skip / window close | `outcome`: `completed` \| `skipped` \| `dismissed`; `last_step`; interactive metadata (`ax_trusted_at_start`, `did_grant_ax_in_onboarding`, `skipped_ax_to_copy_only`, `ax_trusted_at_finish`, `did_interactive_copy`, `did_hotkey_open`, `did_interactive_paste`, `used_fallback_button`, `paste_mode_selected`) |
| `panel_opened` | Timeline panel shown | `source`: `hotkey` \| `status_item` \| `menu`; `history_count_bucket`; `session_id` |
| `panel_closed` | Timeline panel hidden | `duration_ms_bucket`; `did_stage`; `close_reason` (`staged` \| `escape` \| `outside_click` \| `hotkey_toggle` \| `app_deactivate`); `did_preview`; `did_click_card`; `session_id` |
| `session_summary` | Same moment as panel close | `opens`; `stages`; `searches`; `search_had_zero_results`; `previews`; `edits_started`; `edits_saved`; `session_id` |
| `clip_staged` | Item staged to system pasteboard from timeline | `mode`; `trigger`; `clip_type`; `tab`; `age_bucket`; `session_id?` |
| `plain_paste` | ⌃⌘V paste without formatting | `success`; `fail_reason?` (`empty` \| `accessibility`) |
| `paste_stack_session` | Paste Stack closed (one event per open→close) | `direction`; `duration_ms_bucket`; `collected_count_bucket`; `paste_next_count`; `paste_next_attempts`; `empty_paste_next_count`; `paste_next_without_ax`; `accessibility_trusted_at_open`; `accessibility_trusted_at_close`; `last_fail_reason?` |
| `update_interaction` | Sparkle update funnel | `action`; `source` (`auto` \| `menu` \| `settings`); `from_version`; `to_version?`; `result?` |

### `update_interaction` notes

- `action`: `check` · `found` · `download` · `shown` · `install` · `dismiss` · `not_found` · `fail`.
- `shown` records presentation of Sparkle's update prompt. Its `result` is `ready_to_install` when the update is prepared, or `update_available` when downloading or preparation is still needed.
- Automatic reminders use `source: auto`, including when a completed background download opens the install-and-relaunch prompt. Menu and Settings checks retain their respective sources.
- Sparkle's `SUNoUpdateError` is not reported as `fail` (already reported via `not_found` / `no_update`). User-canceled or deferred authorization maps to `dismiss` (`install_cancelled` or `authorize_later`), and real abort failures use fixed low-cardinality `result` values: `appcast_offline`, `appcast_failed`, `running_from_dmg`, `download_failed`, `validation_failed`, `install_failed`, `config_error`, `network_failed`, or `aborted`.
- Failure classification is phase-aware: Sparkle wraps appcast fetch errors as `SUDownloadError` (2001), so `appcast`-phase fetch failures are unwrapped via `NSUnderlyingErrorKey` and reported as `appcast_offline` (for offline/DNS/connection-lost `NSURLError` codes) or `appcast_failed`, rather than `download_failed`. Background checks skip silently while offline and retry once after reconnect. Archive download failures reported by `failedToDownloadUpdate` suppress the duplicate `didAbortWithError` emission in the same cycle.
- Only version numbers and the fixed action, source, and result values are sent; update payloads and release-note contents are not collected. Existing download, choice, and installation events are unchanged.

### Buckets (fixed cardinality)

- `history_count_bucket`: `0` · `1-10` · `11-50` · `51-200` · `200+`
- `duration_ms_bucket`: `<1s` · `1-3s` · `3-10s` · `10-30s` · `30-60s` · `60s+`
- `age_bucket`: `<1m` · `<1h` · `<1d` · `<1w` · `older` · `multi`
- `collected_count_bucket` (Paste Stack): `0` · `1-3` · `4-10` · `11+`

### `clip_type` values

`text` · `richText` · `html` · `image` · `file` · `url` · `mixed` · `multi`

### `clip_staged.trigger` values

`double_click` · `card_hover` · `hotkey_1_9` · `return` · `shift_return` · `cmd_c` · `context_menu`

### `paste_stack_session` notes

- Fired **once** when the stack closes (or on app quit if still open) — not per paste-next — to limit PostHog volume.
- `direction`: `fifo` \| `lifo`
- `last_fail_reason` (optional): `empty` \| `accessibility` \| `stage_failed`
- Search quality is **not** a separate event; `searches` + `search_had_zero_results` live on `session_summary` (once per panel close). Type filters are not tracked.
- Clipboard capture (`clip_captured`) is **not** reported — high volume, low product signal; use `panel_opened.history_count_bucket` and `clip_staged.clip_type` instead.

## Never collected

- Clipboard text, HTML, RTF, or previews
- OCR text from images
- Image / file bytes or local paths
- Full search query strings
- Clip titles (often derived from content)
- Source app clipboard payloads
- MCP / Agent API payloads

## Implementation

- Client: `Sources/PasteIt/Analytics/`
- Sparkle hooks: `Sources/PasteIt/App/UpdateChecker.swift`
- Toggle: `AppSettings.analyticsEnabled` → Settings → Privacy
- PostHog dashboard setup (journeys, KPIs, insight recipes): [`ops/analytics-dashboard.md`](ops/analytics-dashboard.md)

macOS does **not** provide a reliable uninstall callback; churn is inferred from silence (`app_open` / panel activity), not an `uninstall` event.
