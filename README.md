# TidyBar

A lightweight macOS menubar manager. One chevron toggle — click `‹` to collapse your overflow icons, click `›` to bring them back.

Inspired by [Bartender](https://www.macbartender.com/) and [Ice](https://github.com/jordanbaird/Ice), built from scratch as a minimal open-source alternative.

---

## Features

- **One-click toggle** — a single `‹` / `›` chevron in your menubar hides or restores everything to its left
- **Zero configuration** — drag the toggle to set your cutoff point, that's it
- **Non-destructive** — icons are moved off-screen, not killed; they restore perfectly
- **Respects system icons** — Clock, Control Center, Spotlight, and other Apple items are never touched
- **Clean exit** — all icons are restored when TidyBar quits

## Requirements

- macOS 13 Ventura or later
- Accessibility permission (granted once on first launch)

## Installation

### Build from source

1. Clone the repo:
   ```sh
   git clone https://github.com/yourusername/TidyBar.git
   cd TidyBar
   ```

2. Install [xcodegen](https://github.com/yonaskolb/XcodeGen) if you don't have it:
   ```sh
   brew install xcodegen
   ```

3. Generate the Xcode project and open it:
   ```sh
   xcodegen generate
   open TidyBar.xcodeproj
   ```

4. In Xcode, set your signing Team under **Signing & Capabilities**, then press **Cmd+R**.

### First launch

TidyBar will show an onboarding window asking for Accessibility access. Click **Open System Settings** and enable TidyBar under **Privacy & Security → Accessibility**. The app activates automatically — no restart needed.

## Usage

| Action | Result |
|---|---|
| Click `‹` | Hides all menubar icons to the left of the toggle |
| Click `›` | Restores all hidden icons |
| **Cmd+drag** `‹` | Repositions the toggle (standard macOS behavior) |

## How it works

TidyBar uses the macOS [Accessibility API](https://developer.apple.com/documentation/applicationservices/axuielement_h) to discover and reposition other apps' menubar item windows. On hide, icons are moved to an off-screen coordinate (`-10000, -10000`). On show, they're moved back to their original positions. No private APIs are used.

Because the Accessibility API requires cross-process window access, TidyBar cannot be sandboxed and is therefore not available on the Mac App Store.

## Distribution

Distribute as a notarized `.app` or DMG. The app is not sandboxed, so Mac App Store distribution is not possible.

## License

MIT — see [LICENSE](LICENSE).
