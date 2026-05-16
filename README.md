# TidyBar

A lightweight macOS menubar manager. One chevron toggle — click `‹` to hide your overflow icons behind a solid overlay, click `›` to bring them back.

Inspired by [Bartender](https://www.macbartender.com/) and [Ice](https://github.com/jordanbaird/Ice), built from scratch as a minimal open-source alternative.

---

## Features

- **One-click toggle** — a single `‹` / `›` chevron hides or restores everything to its left
- **Solid color overlay** — covers hidden icons with a color you pick; eyedropper included
- **Live settings** — color and position changes apply instantly while the overlay is open
- **Right-click menu** — Hide/Show, Settings, About, and Quit from the chevron
- **Respects system icons** — Clock, Control Center, Spotlight, and other Apple items are never touched
- **Clean exit** — overlay is removed when TidyBar quits

## Requirements

- macOS 13 Ventura or later
- [xcodegen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

## Install

```sh
git clone https://github.com/nvillapiano/tidybar.git
cd tidybar
make install
```

That's it. TidyBar will appear in your menubar. If macOS blocks the app on first launch, go to **System Settings → Privacy & Security** and click **Open Anyway**.

## Build commands

Run these from the project directory:

| Command | What it does |
|---|---|
| `make build` | Builds a Release `.app` into `.build/` |
| `make install` | Builds and copies to `/Applications` |
| `make run` | Builds and launches immediately |
| `make uninstall` | Removes `/Applications/TidyBar.app` |
| `make clean` | Deletes the `.build` folder |

## Usage

| Action | Result |
|---|---|
| Left-click `‹` | Shows the overlay, hiding icons to the left |
| Left-click `›` | Removes the overlay, restoring icons |
| Right-click `‹` | Opens the context menu |
| **Cmd+drag** `‹` | Repositions the toggle (standard macOS behavior) |

### Settings

Right-click the chevron and choose **Settings…** to configure:

- **Color** — pick any color with the system color picker; use the eyedropper to sample your menubar
- **Left edge** — how far left the overlay extends; nudge with `←` `→` keys

## How it works

TidyBar places a borderless `NSPanel` at window level 26 (one above the status bar) to cover the overflow zone. No icons are moved or killed — they're simply hidden behind the overlay and fully restored on dismiss. No Accessibility permission required.

Because TidyBar is not sandboxed it cannot be distributed via the Mac App Store.

## License

MIT — see [LICENSE](LICENSE).
