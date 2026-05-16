import AppKit

@MainActor
final class MenuBarOverlayWindow {

    private var panel: NSPanel?

    func show(from startX: CGFloat, to endX: CGFloat) {
        guard let screen = NSScreen.main, endX > startX else { return }

        let menuBarY = screen.visibleFrame.maxY
        let menuBarHeight = screen.frame.maxY - menuBarY
        guard menuBarHeight > 0 else { return }

        let size = CGSize(width: endX - startX, height: menuBarHeight)
        let frame = CGRect(origin: CGPoint(x: startX, y: menuBarY), size: size)

        let p = NSPanel(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        p.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 1)
        p.backgroundColor = .clear
        p.isOpaque = false
        p.hasShadow = false
        p.ignoresMouseEvents = false
        p.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        p.isReleasedWhenClosed = false

        let content = NSView(frame: CGRect(origin: .zero, size: size))

        // Capture the real menubar appearance then blur to smear out the icons
        if let shot = captureMenuBar(from: startX, to: endX, menuBarHeight: menuBarHeight, screen: screen),
           let blurredShot = blurred(shot) {
            let imgView = NSImageView(frame: CGRect(origin: .zero, size: size))
            imgView.image = blurredShot
            imgView.imageScaling = .scaleAxesIndependently
            content.addSubview(imgView)
        } else {
            content.wantsLayer = true
            content.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        }

        p.contentView = content
        p.orderFrontRegardless()
        panel = p
    }

    func hide() {
        panel?.orderOut(nil)
        panel = nil
    }

    // MARK: - Screen capture

    private func captureMenuBar(from startX: CGFloat, to endX: CGFloat,
                                menuBarHeight: CGFloat, screen: NSScreen) -> NSImage? {
        // Capture the full display then crop — CGDisplayCreateImage uses top-left origin
        guard let full = CGDisplayCreateImage(CGMainDisplayID()) else { return nil }
        let scale = screen.backingScaleFactor
        let cropRect = CGRect(
            x: startX * scale,
            y: 0,
            width: (endX - startX) * scale,
            height: menuBarHeight * scale
        ).integral
        guard let cropped = full.cropping(to: cropRect) else { return nil }
        return NSImage(cgImage: cropped,
                       size: CGSize(width: endX - startX, height: menuBarHeight))
    }

    // MARK: - Blur (scale down → scale up; two CGContext passes cancel the flip)

    private func blurred(_ image: NSImage) -> NSImage? {
        guard let src = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return nil }

        let w = src.width, h = src.height
        let cs = CGColorSpaceCreateDeviceRGB()
        let info = CGImageAlphaInfo.premultipliedFirst.rawValue

        let sw = max(1, w / 10), sh = max(1, h / 10)
        guard let smallCtx = CGContext(data: nil, width: sw, height: sh,
                                       bitsPerComponent: 8, bytesPerRow: 0,
                                       space: cs, bitmapInfo: info) else { return nil }
        smallCtx.interpolationQuality = .high
        smallCtx.draw(src, in: CGRect(x: 0, y: 0, width: sw, height: sh))
        guard let small = smallCtx.makeImage() else { return nil }

        guard let bigCtx = CGContext(data: nil, width: w, height: h,
                                     bitsPerComponent: 8, bytesPerRow: 0,
                                     space: cs, bitmapInfo: info) else { return nil }
        bigCtx.interpolationQuality = .high
        bigCtx.draw(small, in: CGRect(x: 0, y: 0, width: w, height: h))
        guard let result = bigCtx.makeImage() else { return nil }

        return NSImage(cgImage: result, size: image.size)
    }
}
