# Changelog

All notable changes to AI Limit Status are documented here.

The project follows Semantic Versioning for public releases.

## [1.4.0](https://github.com/farhans-codes/ai_limit_status/compare/v1.3.0...v1.4.0) (2026-12-27)


### Added

* **usage:** choose which Antigravity group the status shortcut shows ([89963f8](https://github.com/farhans-codes/ai_limit_status/commit/89963f82b563811b087fae8d70a8df70725286fc))
* **usage:** choose which Antigravity group the status shortcut shows ([2c86343](https://github.com/farhans-codes/ai_limit_status/commit/2c8634378cba9c54551f302c3f354f46678e849e))
* **usage:** make the Antigravity group choice a labelled switch ([8fe1e9d](https://github.com/farhans-codes/ai_limit_status/commit/8fe1e9dd77c939c22879b3bbf02236f72e334e92))


### Fixed

* **ci:** update flutter-action so Windows builds can unpack Flutter ([3789115](https://github.com/farhans-codes/ai_limit_status/commit/3789115b75e3ac73ce4b22b16980cfed99e323ae))

## [1.3.0](https://github.com/farhans-codes/ai_limit_status/compare/v1.2.0...v1.3.0) (2026-12-10)


### Added

* **release:** publish the Windows installer to winget ([0247975](https://github.com/farhans-codes/ai_limit_status/commit/0247975b6bb29a79b3df47f0003db16d77bfb46d))
* **release:** publish the Windows installer to winget ([8db0c7e](https://github.com/farhans-codes/ai_limit_status/commit/8db0c7eb62e27d555f6f882978c529f6668f21ee))


### Fixed

* **claude:** ask for sign-in when the stored token can no longer be refreshed ([2607622](https://github.com/farhans-codes/ai_limit_status/commit/2607622ca008d0ec6243618f12994c339f4797f2))
* **usage:** hide cached usage older than 30 minutes ([696c61c](https://github.com/farhans-codes/ai_limit_status/commit/696c61cd7e7d36dc8053c4c4a5d5e6b773069a70))
* **usage:** stop showing outdated usage as current ([3bab4cf](https://github.com/farhans-codes/ai_limit_status/commit/3bab4cf691dcc1eff9b22342448de0b376b5c6a5))

## [1.2.0](https://github.com/farhans-codes/ai_limit_status/compare/v1.1.0...v1.2.0) (2026-11-29)


### Added

* **usage:** read Antigravity usage from the agy command-line tool ([c57ae2f](https://github.com/farhans-codes/ai_limit_status/commit/c57ae2f54a3d250baf2abe9fa9323b4d90a140dc))
* **usage:** read Antigravity usage from the IDE ([0ff66c6](https://github.com/farhans-codes/ai_limit_status/commit/0ff66c6b9a521c16293e15959c2aed2415a7c8b5))
* **usage:** show where Antigravity usage was read from ([4c31feb](https://github.com/farhans-codes/ai_limit_status/commit/4c31feb13ef297a28601825123d63530b02865f1))


### Fixed

* **usage:** find Antigravity wherever it is installed ([4a1339e](https://github.com/farhans-codes/ai_limit_status/commit/4a1339e2b07ca80cdef86357e13d26131c6a082d))

## [1.1.0](https://github.com/farhans-codes/ai_limit_status/compare/v1.0.1...v1.1.0) (2026-11-26)


### Added

* **usage:** add Antigravity usage ([c446d19](https://github.com/farhans-codes/ai_limit_status/commit/c446d19e2eb708aee540a384cddcf155468e935e))
* **status:** pin providers to the status shortcut from their cards ([45ef44b](https://github.com/farhans-codes/ai_limit_status/commit/45ef44bb48d76c554c97e73e62a8f221f827a622)), closes [#52](https://github.com/farhans-codes/ai_limit_status/issues/52)

## [1.0.1] - 2026-11-17

### Added

- Check for new versions in the background and show a red dot on the Settings
  button, plus one notification, when an update is available.

### Fixed

- Refresh now reads Claude again instead of showing a result from a few
  minutes earlier.

## [1.0.0] - 2026-11-17

### Added

- Install app updates in one click from Settings: the app downloads the new
  version, replaces itself, and restarts.
- Troubleshooting guide in the README for duplicate Claude or Codex installs.

### Fixed

- Find the right Claude or Codex CLI after a slow login instead of falling back
  to a stale second install, and run CLIs installed through npm or Homebrew.
- Size the popover to its content so hiding a provider leaves no empty space.

## [0.12.1] - 2026-11-16

### Fixed

- Read Claude Code's macOS keychain credential without asking for the login
  password, and pick up a token rotated by Claude Code on the next refresh.
- Keep Claude connected after its token expires by letting Claude Code refresh
  its own sign-in, and only show the sign-in action when Claude Code itself
  reports being signed out.
- Poll Claude usage less often to avoid being rate limited.

## [0.12.0] - 2026-11-09

### Added

- Show the local reset time alongside the reset day and countdown in Codex
  and Claude usage cards.

## [0.11.0] - 2026-11-09

### Added

- Check for updates in Settings and download the latest macOS DMG or Windows
  installer when a newer version is available.

## [0.10.0] - 2026-11-09

### Added

- Show the local reset day alongside each Codex and Claude limit countdown,
  using Today or Tomorrow when applicable.

## [0.9.2] - 2026-11-01

### Fixed

- Show Claude's sign-in action when a secure-store credential is rejected,
  instead of leaving usage temporarily unavailable indefinitely.
- Retry a credential already rotated by Claude Code and reconnect after
  sign-in without restarting the app or waiting for an old token's cooldown.

## [0.9.1] - 2026-11-01

### Changed

- Show Claude's overall weekly allowance by default, with Weekly and Fable
  weekly choices for the menu bar and Windows taskbar shortcut.
- Migrate existing five-hour shortcut preferences to Weekly while preserving
  Fable preferences.
- Stop displaying Claude's five-hour allowance and sending its usage or reset
  notifications, including when reading cached data. Codex limits and Claude
  weekly notifications are unchanged.

### Fixed

- Align the macOS DMG installer icons with the background artwork.
- Keep the installer background inside the signed application bundle so no
  standalone background image appears in Finder.
- Extend the DMG background to cover resized Finder windows.

### Maintenance

- Update flutter_local_notifications to 22.3.2 and refresh the GitHub Actions
  artifact upload and download actions.

## [0.8.1] - 2026-09-03

### Fixed

- Use an opaque black background for the Windows popup so other applications
  cannot show through it, while preserving the macOS glass effect.

## [0.8.0] - 2026-09-03

### Added

- Show disconnected providers in the details window with the reason and the
  matching action (install, sign in, connect claude.ai) instead of hiding
  them; the Windows taskbar and macOS menu bar now show `—` for a visible but
  disconnected provider.
- Add **Show Codex** / **Show Claude** switches in App settings so a provider
  can be hidden deliberately (hidden providers are not read at all).
- Refresh a file-backed Claude Code OAuth token shortly before it expires
  through Claude Code's own OAuth client and write it back to
  `.credentials.json`, so Windows users who do not run `claude` daily keep
  live Claude usage.
- Distinguish an expired claude.ai session from a Cloudflare challenge in the
  Claude card so users know whether signing in again will help.
- Write a small local diagnostic log (`logs/app.log`) of window and provider
  events, without tokens or usage payloads, to make bug reports actionable.

### Fixed

- Open the Windows details window reliably from the taskbar indicators: the
  runner now positions, shows, focuses, and toggles the window natively from
  the click handler (anchored to the indicators and clamped to the monitor
  work area) instead of a Dart round trip through screen and window plugins,
  and no longer races the startup `hide()` against the stock first-frame
  `Show()`.
- Stop the taskbar overlay from re-asserting its topmost position every
  second when nothing changed, which could disturb the open details window.
- Report the most actionable Claude connection issue (signed-out CLI, rejected
  browser session, Cloudflare block) instead of collapsing everything into
  "CLI not found".
- Honour `CLAUDE_SECURESTORAGE_CONFIG_DIR` when locating `.credentials.json`.

## [0.7.0] - 2026-08-31

### Added

- Fall back to the user's existing claude.ai browser session on macOS when the
  Claude OAuth usage endpoint is unavailable or rate limited.
- Fall back to the user's existing ChatGPT browser session on macOS when both
  Codex OAuth and local CLI usage reads are unavailable.
- Add an opt-in Chrome, Edge, and Firefox Native Messaging bridge on Windows so
  the same in-memory ChatGPT and Claude browser fallbacks work without reading
  Chromium's encrypted cookie database directly.

### Fixed

- Let Anthropic validate stored Claude access tokens instead of treating the
  local expiry timestamp as a forced sign-out, preventing valid CLI sessions
  from repeatedly showing the sign-in prompt.

## [0.6.1] - 2026-08-31

### Added

- Showed the app version at the bottom of the settings dialog.

### Fixed

- Read the Claude CLI's macOS keychain entry natively through
  Security.framework, so one "Always Allow" keeps every later read silent
  instead of the `security` tool timing out or prompting repeatedly.

## [0.6.0] - 2026-08-31

### Changed

- Read Codex usage from the CLI's stored sign-in (`auth.json`) through the
  provider usage endpoint first, refreshing tokens shortly before they expire,
  and keep the `codex app-server` probe as a fallback with
  read-only, non-interactive launch arguments.

### Fixed

- Located Codex and Claude executables installed through version managers
  (nvm, fnm, mise, volta, scoop, npm-global, bun) and honored the
  `CODEX_CLI_PATH` and `CLAUDE_CLI_PATH` overrides, using the login shell's
  PATH on macOS where GUI apps see a minimal PATH.
- Ran npm `.cmd` shims through cmd.exe without double-escaped arguments and
  terminated the whole Codex probe process tree on Windows so orphaned
  processes no longer accumulate.
- Read Claude credentials from `.credentials.json` (including
  `CLAUDE_CONFIG_DIR`) when the macOS keychain entry is denied or missing,
  and kept the last known percentages instead of asking for a new sign-in
  when a stored Claude token merely lapsed between CLI runs.

## [0.5.3] - 2026-08-20

### Fixed

- Kept the Windows details window visible while users interact with the
  taskbar, notification area, and overflow controls, while preserving
  outside-click dismissal.
- Made the complete transparent Windows taskbar status surface clickable,
  including the space between each provider icon and percentage.
- Hid the internal macOS DMG background asset from the Finder installer canvas
  without removing the branded installer artwork.

## [0.5.2] - 2026-08-20

### Fixed

- Prevented the Windows details popup from briefly hiding and reopening when
  its taskbar status control is clicked.
- Replaced the placeholder Codex taskbar mark with the proper OpenAI glyph.

## [0.5.1] - 2026-08-20

### Fixed

- Removed the colored backgrounds from the Windows taskbar indicators so they
  appear directly on the transparent taskbar surface.
- Removed the retained native Windows frame that caused a second rounded border
  around the glass-style details window.

## [0.5.0] - 2026-08-18

### Added

- Added a Claude shortcut preference for choosing between the normal five-hour
  limit and the Fable weekly limit in the macOS menu bar or Windows taskbar.
- Added a bundled custom chime for usage warnings, reset reminders, and restored
  limit notifications on macOS and Windows.

### Changed

- Replaced the separate Windows notification-area badges with an experimental
  taskbar overlay that shows blue Codex and orange Claude indicators side by
  side and preserves the existing click and context-menu actions.
- Increased the macOS menu-bar provider icon and percentage sizes and aligned
  them vertically with neighboring status items.

## [0.4.1] - 2026-08-18

### Fixed

- Bundled the Visual C++ runtime DLLs required by Flutter in both the Windows
  installer and portable release, preventing startup failures on clean Windows
  installations.
- Clarified that the complete portable archive must be extracted before the
  application is opened so Windows can load every bundled dependency.

## [0.4.0] - 2026-08-18

### Added

- Added native Windows tray badges that show the live Codex and Claude
  remaining percentages directly in the notification area.
- Added dynamic Claude Fable weekly usage when Anthropic reports a scoped Fable
  limit through either the current or legacy usage response schema.

### Changed

- Replaced the single static Windows tray icon with separate provider-colored
  status badges while keeping the combined usage details in the hover tooltip.
- Unified Codex and Claude background usage refreshes on a two-minute cadence.
- Upgraded the details window with layered glass surfaces and removed redundant
  live-state and automatic-refresh labels.

## [0.3.3] - 2026-08-17

### Changed

- Upgraded and fully pinned the macOS DMG metadata toolchain.
- Made the DMG build script select a compatible Python 3.10+ interpreter and
  report an actionable error when one is unavailable.
- Simplified the DMG artwork so the installation controls and project privacy
  details fit within the visible Finder area.
- Removed redundant warning emoji from low-remaining usage notifications.

### Fixed

- Restored the branded Finder background in macOS Tahoe DMG windows.

## [0.3.2] - 2026-08-17

### Added

- Added a branded macOS DMG layout with installation guidance and concise
  project information.

### Changed

- Made macOS DMG creation deterministic in the release workflow using a pinned
  packaging dependency.
- Documented the custom DMG background limitation in macOS Tahoe while keeping
  drag-to-Applications installation fully supported.

## [0.3.1] - 2026-08-17

### Added

- Direct macOS and Windows download links in the project README.

### Changed

- Adopted version-independent filenames for release downloads and the Windows
  installer.
- Extended CI coverage and the documented contribution flow to the protected
  `develop` branch.
- Updated pinned GitHub Actions used to build and publish releases.

### Fixed

- Prevented small upstream reset-time changes from producing repeated false
  restored notifications for Claude five-hour and weekly limits.
- Limited remaining-usage and reset countdown alerts to actual threshold
  entries instead of reevaluating them on every refresh.

## [0.3.0] - 2026-08-16

### Added

- Dynamic provider visibility based on locally installed CLIs.
- Notification permission and launch-at-startup settings.
- Restored notifications for Claude five-hour and provider weekly limits.
- Five-hour reset reminders at one hour, 30 minutes, and 10 minutes.
- Weekly reset reminders at one day, 12 hours, five hours, and one hour.
- Remaining-usage warnings at 50%, 20%, and 10%.

### Changed

- Reworked notification copy to distinguish restored limits from countdown
  reminders.
- Improved Claude connection reliability and cached usage behavior.

## [0.2.2] - 2026-08-13

### Added

- macOS menu-bar and Windows system-tray status.
- Guided Codex and Claude setup.
- Local usage caching and duplicate-instance protection.

[Unreleased]: https://github.com/farhans-codes/ai_limit_status/compare/v0.7.0...HEAD
[0.7.0]: https://github.com/farhans-codes/ai_limit_status/compare/v0.6.1...v0.7.0
[0.6.1]: https://github.com/farhans-codes/ai_limit_status/compare/v0.6.0...v0.6.1
[0.6.0]: https://github.com/farhans-codes/ai_limit_status/compare/v0.5.3...v0.6.0
[0.5.3]: https://github.com/farhans-codes/ai_limit_status/compare/v0.5.2...v0.5.3
[0.5.2]: https://github.com/farhans-codes/ai_limit_status/compare/v0.5.1...v0.5.2
[0.5.1]: https://github.com/farhans-codes/ai_limit_status/compare/v0.5.0...v0.5.1
[0.5.0]: https://github.com/farhans-codes/ai_limit_status/compare/v0.4.1...v0.5.0
[0.4.1]: https://github.com/farhans-codes/ai_limit_status/compare/v0.4.0...v0.4.1
[0.4.0]: https://github.com/farhans-codes/ai_limit_status/compare/v0.3.3...v0.4.0
[0.3.3]: https://github.com/farhans-codes/ai_limit_status/compare/v0.3.2...v0.3.3
[0.3.2]: https://github.com/farhans-codes/ai_limit_status/compare/v0.3.1...v0.3.2
[0.3.1]: https://github.com/farhans-codes/ai_limit_status/compare/v0.3.0...v0.3.1
[0.3.0]: https://github.com/farhans-codes/ai_limit_status/releases/tag/v0.3.0
[0.2.2]: https://github.com/farhans-codes/ai_limit_status/releases/tag/v0.2.2
