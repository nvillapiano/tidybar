# Changelog

All notable changes to TidyBar will be documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
TidyBar uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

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
