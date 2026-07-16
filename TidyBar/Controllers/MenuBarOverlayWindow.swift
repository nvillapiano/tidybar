import AppKit

@MainActor
final class MenuBarOverlayWindow {

    private var panels: [NSPanel] = []

    func show(from startX: CGFloat, to endX: CGFloat) {
        hide()
        guard endX > startX else { return }

        let width = endX - startX

        // The menu bar extras physically live on the display that currently owns
        // the menu bar — the one whose frame contains the chevron (endX). We mirror
        // the overlay onto every other display at the same offset from its right edge.
        let anchor = NSScreen.screens.first { $0.frame.minX <= endX && endX <= $0.frame.maxX }
            ?? NSScreen.main
        guard let anchor else { return }

        let rightInset = anchor.frame.maxX - endX

        for screen in NSScreen.screens {
            if let panel = makePanel(for: screen, width: width, rightInset: rightInset) {
                panels.append(panel)
            }
        }
    }

    func hide() {
        for panel in panels { panel.orderOut(nil) }
        panels.removeAll()
    }

    // MARK: - Panel construction

    private func makePanel(for screen: NSScreen, width: CGFloat, rightInset: CGFloat) -> NSPanel? {
        let menuBarY = screen.visibleFrame.maxY
        let menuBarHeight = screen.frame.maxY - menuBarY
        // A display with separate Spaces off (or no menu bar) has no strip to cover.
        guard menuBarHeight > 0 else { return nil }

        var originX = screen.frame.maxX - rightInset - width
        var panelWidth = width

        // Clamp to this screen so a wide span never spills off a narrower display.
        if originX < screen.frame.minX {
            panelWidth -= (screen.frame.minX - originX)
            originX = screen.frame.minX
        }
        guard panelWidth > 0 else { return nil }

        let frame = CGRect(x: originX, y: menuBarY, width: panelWidth, height: menuBarHeight)

        let p = NSPanel(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        p.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 1)
        p.hasShadow = false
        p.ignoresMouseEvents = false
        p.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        p.isReleasedWhenClosed = false

        p.backgroundColor = overlayColor
        p.isOpaque = overlayColor.alphaComponent >= 1.0

        p.orderFrontRegardless()
        return p
    }

    // MARK: - Color

    private var overlayColor: NSColor {
        guard let raw = UserDefaults.standard.string(forKey: "overlayColor") else {
            return NSColor.windowBackgroundColor
        }
        let parts = raw.split(separator: ",").compactMap { Double($0) }
        guard parts.count == 4 else { return NSColor.windowBackgroundColor }
        return NSColor(srgbRed: parts[0], green: parts[1], blue: parts[2], alpha: parts[3])
    }
}
