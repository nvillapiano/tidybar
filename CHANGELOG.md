# Changelog

All notable changes to TidyBar will be documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
TidyBar uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

### Added
- **`tidybar` command-line control.** `tidybar on` / `off` / `restart` /
  `status` launch, quit (graceful with a force fallback for a hung app), or
  check TidyBar without opening Activity Monitor. Install with
  `npm run install:cli`.

### Fixed
- **Menu bar overlay now covers all displays.** On multi-monitor setups the
  overlay previously appeared on the main display only; it now renders on every
  screen that has a menu bar.

## [1.1.0] — 2026-07-14

### Added
- **Pre-built DMG download via GitHub Actions.** Every `v*` tag push triggers
  a macOS build on GitHub Actions and publishes `TidyBar.dmg` to GitHub Releases.
  No Xcode required to install.
- **`npm run migrate`** — quits any running TidyBar instance, copies the built
  `TidyBar.app` to `/Applications`, strips quarantine attributes, and relaunches.
- **`npm run build:full`** — single command that builds and installs:
  `npm run build` then `npm run migrate`.
- **`npm run release`** — pushes main and creates the version tag from
  `package.json`, triggering the GitHub Actions release workflow.
- **`npm run release:patch`** — manual escape hatch for critical patch releases;
  bumps patch version, updates `Info.plist`, commits, and tags.

### Fixed
- **Stable code signing across rebuilds.** `build.sh` now signs with a
  `TidyBar Dev` self-signed certificate (created once in Keychain Access) so
  macOS keeps the Accessibility permission grant between rebuilds. Falls back
  to ad-hoc signing with a warning if the cert is not found.

## [1.0.0] — 2026-05-16

### Added
- Menubar toggle chevron (`‹` / `›`) — left-click to hide overflow icons, click again to restore
- Solid color overlay covers the hidden zone; fully configurable in Settings
- Color picker with eyedropper to sample any color from the screen
- Overlay left-edge slider (100–900 px) with live preview and `←` `→` arrow key support
- Right-click context menu — Hide/Show, Settings…, About TidyBar, Quit
- About panel with app description via `orderFrontStandardAboutPanel`
- Real-time overlay refresh — color and position changes apply instantly while overlay is open
- Rescue mode — on startup, any menubar icons stranded off-screen by a previous session are automatically restored via the Accessibility API
- Multi-monitor support — menubar region detection across all connected screens
- `make install` build pipeline — no Xcode required after initial setup
- Launch at Login toggle (via `SMAppService`)

### Technical
- `NSPanel` at window level 26 (one above `NSStatusBarWindowLevel`) covers the overflow zone
- `NSVisualEffectView(.menu)` replaced by configurable solid `NSColor` for reliability
- Overlay color stored as sRGB components in `UserDefaults`; `StorableColor` bridges SwiftUI `Color` ↔ `AppStorage`
- `NSEvent` local monitor handles arrow key input in Settings independent of SwiftUI focus state
- `UserDefaults.didChangeNotification` drives live overlay refresh from `StatusBarController`

[Unreleased]: https://github.com/nvillapiano/tidybar/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/nvillapiano/tidybar/releases/tag/v1.0.0
