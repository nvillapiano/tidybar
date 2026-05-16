import AppKit
import ApplicationServices
import CoreGraphics

@MainActor
final class MenuBarItemManager {

    private(set) var discoveredItems: [CGWindowID: MenuBarItem] = [:]

    // Set by StatusBarController after its NSStatusItem is created
    var toggleItemPID: pid_t = ProcessInfo.processInfo.processIdentifier

    // MARK: - Discovery

    func discoverMenuBarWindows() {
        guard let windowList = CGWindowListCopyWindowInfo(
            [.optionAll, .excludeDesktopElements],
            kCGNullWindowID
        ) as? [[CFString: Any]] else { return }

        var found: [CGWindowID: MenuBarItem] = [:]

        for info in windowList {
            guard
                let level = info[kCGWindowLayer] as? Int,
                level == 25,  // kCGStatusBarWindowLevel
                let windowIDRaw = info[kCGWindowNumber] as? Int,
                let pidRaw = info[kCGWindowOwnerPID] as? Int,
                let boundsDict = info[kCGWindowBounds] as? [String: CGFloat]
            else { continue }

            let windowID = CGWindowID(windowIDRaw)
            let pid = pid_t(pidRaw)

            // Skip our own process
            if pid == ProcessInfo.processInfo.processIdentifier { continue }

            // Skip Apple system processes
            if isAppleSystemProcess(pid) { continue }

            let frame = CGRect(
                x: boundsDict["X"] ?? 0,
                y: boundsDict["Y"] ?? 0,
                width: boundsDict["Width"] ?? 0,
                height: boundsDict["Height"] ?? 0
            )

            // Skip windows that aren't in any screen's menubar region
            guard isInMenuBarRegion(frame: frame) else { continue }

            let ownerName = info[kCGWindowOwnerName] as? String ?? "Unknown"

            // Preserve original position for items we already track
            let existing = discoveredItems[windowID]
            let originalPos = existing?.originalPosition ?? CGPoint(x: frame.origin.x, y: frame.origin.y)

            found[windowID] = MenuBarItem(
                windowID: windowID,
                ownerPID: pid,
                ownerName: ownerName,
                frame: frame,
                originalPosition: originalPos,
                isHidden: existing?.isHidden ?? false
            )
        }

        discoveredItems = found
    }

    // MARK: - Toggle X detection

    func toggleWindowX() -> CGFloat? {
        guard let windowList = CGWindowListCopyWindowInfo(
            [.optionAll], kCGNullWindowID
        ) as? [[CFString: Any]] else { return nil }

        let ourPID = ProcessInfo.processInfo.processIdentifier
        for info in windowList {
            guard
                let pid = info[kCGWindowOwnerPID] as? Int,
                pid_t(pid) == ourPID,
                let level = info[kCGWindowLayer] as? Int,
                level == 25,
                let boundsDict = info[kCGWindowBounds] as? [String: CGFloat],
                let x = boundsDict["X"]
            else { continue }
            return x
        }
        return nil
    }

    func itemsInOverflowZone() -> [MenuBarItem] {
        guard let toggleX = toggleWindowX() else { return [] }
        return discoveredItems.values.filter { $0.frame.origin.x < toggleX }
    }

    // MARK: - Hide

    func hideItems(_ items: [MenuBarItem]) {
        let offScreen = CGPoint(x: -10000, y: -10000)
        for item in items {
            moveWindow(for: item, to: offScreen, markHidden: true)
        }
    }

    // MARK: - Show

    func showItems(_ items: [MenuBarItem]) {
        for item in items where item.isHidden {
            moveWindow(for: item, to: item.originalPosition, markHidden: false)
        }
    }

    func showAll() {
        let hidden = discoveredItems.values.filter { $0.isHidden }
        showItems(Array(hidden))
    }

    // MARK: - Core AX movement

    private func moveWindow(for item: MenuBarItem, to destination: CGPoint, markHidden: Bool) {
        let axApp = AXUIElementCreateApplication(item.ownerPID)
        var windowsRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(axApp, kAXWindowsAttribute as CFString, &windowsRef) == .success,
              let windows = windowsRef as? [AXUIElement]
        else { return }

        for axWindow in windows {
            var posRef: CFTypeRef?
            guard AXUIElementCopyAttributeValue(axWindow, kAXPositionAttribute as CFString, &posRef) == .success,
                  let posValue = posRef
            else { continue }

            var currentPos = CGPoint.zero
            guard CFGetTypeID(posValue) == AXValueGetTypeID() else { continue }
            AXValueGetValue(posValue as! AXValue, .cgPoint, &currentPos)

            // Match by current expected position
            let expected = markHidden ? item.frame.origin : CGPoint(x: -10000, y: -10000)
            guard abs(currentPos.x - expected.x) < 2, abs(currentPos.y - expected.y) < 2 else { continue }

            var newPos = destination
            if let newPosValue = AXValueCreate(.cgPoint, &newPos) {
                AXUIElementSetAttributeValue(axWindow, kAXPositionAttribute as CFString, newPosValue)
            }

            if var updated = discoveredItems[item.windowID] {
                updated.isHidden = markHidden
                discoveredItems[item.windowID] = updated
            }
            break
        }
    }

    // MARK: - Helpers

    private func isAppleSystemProcess(_ pid: pid_t) -> Bool {
        NSRunningApplication(processIdentifier: pid)?
            .bundleIdentifier?.hasPrefix("com.apple.") ?? false
    }

    private func isInMenuBarRegion(frame: CGRect) -> Bool {
        // CGWindowList uses top-left origin. The menubar sits at the top of each screen.
        // We allow 40px from the top of any screen.
        for screen in NSScreen.screens {
            // Convert NSScreen frame (bottom-left origin) to CG coordinates (top-left origin)
            let totalHeight = NSScreen.screens.reduce(0.0) { max($0, $1.frame.maxY) }
            let screenTopCG = totalHeight - screen.frame.maxY
            let menuBarRect = CGRect(
                x: screen.frame.minX,
                y: screenTopCG,
                width: screen.frame.width,
                height: 40
            )
            if menuBarRect.contains(CGPoint(x: frame.midX, y: frame.midY)) {
                return true
            }
        }
        return false
    }
}
