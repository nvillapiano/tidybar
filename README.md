# TidyBar

A lightweight macOS menubar manager. One chevron toggle — click `‹` to hide your overflow icons behind a solid overlay, click `›` to bring them back.

Inspired by [Bartender](https://www.macbartender.com/) and [Ice](https://github.com/jordanbaird/Ice), built from scratch as a minimal open-source alternative.

---

## Download

**[→ Download the latest TidyBar.dmg](https://github.com/nvillapiano/tidybar/releases/latest)**

1. Open the DMG and drag **TidyBar.app** to `/Applications`
2. Launch TidyBar — right-click → **Open** on first run to bypass Gatekeeper
3. TidyBar appears as `‹` in your menubar

---

## Features

- **One-click toggle** — a single `‹` / `›` chevron hides or restores everything to its left
- **Solid color overlay** — covers hidden icons with a color you pick; eyedropper included
- **Multi-monitor** — the overlay is drawn on every display that has a menu bar
- **Live settings** — color and position changes apply instantly while the overlay is open
- **Right-click menu** — Hide/Show, Settings, About, and Quit from the chevron
- **Respects system icons** — Clock, Control Center, Spotlight, and other Apple items are never touched
- **Rescue mode** — icons stranded off-screen by a previous session are automatically restored on launch
- **Clean exit** — overlay is removed when TidyBar quits

---

## Requirements

- macOS 13 Ventura or later
- **Build from source only:** [xcodegen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`) and Xcode Command Line Tools (`xcode-select --install`)

---

## Build from Source

```bash
git clone https://github.com/nvillapiano/tidybar.git
cd tidybar
npm run build:full   # build + install to /Applications + relaunch
```

Or step by step:

```bash
npm run build     # compile → TidyBar.app + TidyBar.dmg
npm run migrate   # quit running TidyBar, copy to /Applications, relaunch
```

The Makefile targets still work if you prefer:

| Command | What it does |
|---|---|
| `make build` | Builds a Release `.app` into `.build/` |
| `make install` | Builds and copies to `/Applications` |
| `make run` | Builds and launches immediately |
| `make uninstall` | Removes `/Applications/TidyBar.app` |
| `make clean` | Deletes the `.build` folder |

### Code signing (keeps Accessibility permission across rebuilds)

TidyBar uses Accessibility to restore icons stranded off-screen by a previous session. macOS revokes that permission whenever the binary changes, unless it's signed with a stable identity. Create a local cert once:

1. Open **Keychain Access** → **Certificate Assistant → Create a Certificate…**
2. Name: `TidyBar Dev` · Identity Type: **Self Signed Root** · Certificate Type: **Code Signing**
3. Click **Create**

The build script signs automatically with this cert. Without it, you'll need to re-grant Accessibility after each rebuild.

### First launch (unsigned / locally built)

**Right-click → Open** the first time to bypass Gatekeeper. macOS remembers the choice.

---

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

### Command line

Launch, quit, or restart TidyBar without reaching for Activity Monitor:

```bash
tidybar on        # launch
tidybar off       # quit (graceful, then force if it's hung)
tidybar restart   # off, then on
tidybar status    # is it running?
```

Install the command once (symlinks `bin/tidybar` onto your PATH):

```bash
npm run install:cli               # links to /opt/homebrew/bin/tidybar
TIDYBAR_BIN=~/bin npm run install:cli   # …or choose your own PATH dir
```

Remove it with `npm run uninstall:cli`.

---

## How it works

TidyBar places a borderless `NSPanel` at window level 26 (one above the status bar) on each display that has a menu bar, covering the overflow zone. No icons are moved or killed — they're simply hidden behind the overlay and fully restored on dismiss.

On startup, TidyBar checks for any menubar icons that were left off-screen by a previous session and restores them via the Accessibility API (rescue mode). This is the only function that requires Accessibility permission — the core hide/show toggle does not.

Because TidyBar is not sandboxed it cannot be distributed via the Mac App Store.

---

## Releasing

```bash
# 1. Bump version in package.json
# 2. Update CHANGELOG.md
# 3. Commit and push on a branch, open PR
# 4. Squash-merge with feat: prefix → auto-tag fires → GitHub Actions builds and publishes DMG
```

For critical patch releases: merge the `fix:` PR, then run `npm run release:patch`.

---

## License

MIT — see [LICENSE](LICENSE).
