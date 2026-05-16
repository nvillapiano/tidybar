# Changelog

All notable changes to TidyBar will be documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
TidyBar uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

## [1.0.0] — 2026-05-15

### Added
- Menubar toggle chevron (`‹` / `›`) to hide and show overflow icons
- Accessibility API–based hide/show: icons are moved off-screen and restored to original positions
- Automatic discovery of all non-Apple menubar item windows via `CGWindowListCopyWindowInfo`
- Apple system process filter — Clock, Control Center, Spotlight, Siri and other `com.apple.*` items are never touched
- Onboarding window with deep link to System Settings for Accessibility permission grant
- Polling-based permission detection — activates automatically once access is granted, no restart required
- Icons restored on quit so nothing is left stranded off-screen
- Multi-monitor support — menubar region detection across all connected screens

[Unreleased]: https://github.com/yourusername/TidyBar/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/yourusername/TidyBar/releases/tag/v1.0.0
