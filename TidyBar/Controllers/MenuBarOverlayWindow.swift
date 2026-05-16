import AppKit

@MainActor
final class MenuBarOverlayWindow {

    private var panel: NSPanel?

    func show(from startX: CGFloat, to endX: CGFloat) {
        panel?.orderOut(nil)
        panel = nil
        guard let screen = NSScreen.main, endX > startX else { return }

        let menuBarY = screen.visibleFrame.maxY
        let menuBarHeight = screen.frame.maxY - menuBarY
        guard menuBarHeight > 0 else { return }

        let frame = CGRect(x: startX, y: menuBarY,
                           width: endX - startX, height: menuBarHeight)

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
        panel = p
    }

    func hide() {
        panel?.orderOut(nil)
        panel = nil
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
