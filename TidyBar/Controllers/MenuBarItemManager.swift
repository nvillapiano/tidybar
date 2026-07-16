import AppKit
import ApplicationServices
import CoreGraphics

@MainActor
final class MenuBarItemManager {

    private(set) var discoveredItems: [CGWindowID: MenuBarItem] = [:]

    // MARK: - Startup

    func startupDiscovery() {
        rescueStrandedItems()
        discoverMenuBarWindows()
    }

    // MARK: - Discovery

    func discoverMenuBarWindows() {
        guard let windowList = CGWindowListCopyWindowInfo(
            [.optionAll, .excludeDesktopElements], kCGNullWindowID
        ) as? [[CFString: Any]] else { return }

        var found: [CGWindowID: MenuBarItem] = [:]

        for info in windowList {
            guard
                let level = info[kCGWindowLayer] as? Int, level == 25,
                let windowIDRaw = info[kCGWindowNumber] as? Int,
                let pidRaw = info[kCGWindowOwnerPID] as? Int,
                let boundsDict = info[kCGWindowBounds] as? [String: CGFloat]
            else { continue }

            let windowID = CGWindowID(windowIDRaw)
            let pid = pid_t(pidRaw)
            let ownerName = info[kCGWindowOwnerName] as? String ?? "Unknown"

            if pid == ProcessInfo.processInfo.processIdentifier { continue }
            if isAppleSystemProcess(pid) { continue }

            let frame = CGRect(
                x: boundsDict["X"] ?? 0, y: boundsDict["Y"] ?? 0,
                width: boundsDict["Width"] ?? 0, height: boundsDict["Height"] ?? 0
            )
            guard isInMenuBarRegion(frame: frame) else { continue }

            let originalPos = discoveredItems[windowID]?.originalPosition ?? frame.origin
            found[windowID] = MenuBarItem(
                windowID: windowID, ownerPID: pid, ownerName: ownerName,
                frame: frame, originalPosition: originalPos
            )
        }

        discoveredItems = found
    }

    /// X of the leftmost discovered item — used as the overlay start point.
    func leftmostItemX() -> CGFloat? {
        discoveredItems.values.map { $0.frame.origin.x }.min()
    }

    /// X of the leftmost item on the display whose frame contains `x` (the chevron).
    ///
    /// The menu bar extras only live on one display at a time, but items can be
    /// discovered on several screens across a session. Taking a global minimum
    /// would stretch the overlay from another monitor's left edge all the way to
    /// the chevron, covering the entire menu bar. Constrain the span to the
    /// active display.
    func leftmostItemX(onScreenContaining x: CGFloat) -> CGFloat? {
        guard let screen = NSScreen.screens.first(where: {
            $0.frame.minX <= x && x <= $0.frame.maxX
        }) else {
            return leftmostItemX()
        }
        return discoveredItems.values
            .map { $0.frame.origin.x }
            .filter { screen.frame.minX <= $0 && $0 <= screen.frame.maxX }
            .min()
    }

    // MARK: - Rescue items stranded by a previous AX-move run

    private func rescueStrandedItems() {
        guard AXIsProcessTrusted() else { return }
        guard let windowList = CGWindowListCopyWindowInfo(
            [.optionAll, .excludeDesktopElements], kCGNullWindowID
        ) as? [[CFString: Any]] else { return }

        let ourPID = ProcessInfo.processInfo.processIdentifier

        for info in windowList {
            guard
                let level = info[kCGWindowLayer] as? Int, level == 25,
                let pidRaw = info[kCGWindowOwnerPID] as? Int,
                let boundsDict = info[kCGWindowBounds] as? [String: CGFloat],
                let x = boundsDict["X"], x < -1000
            else { continue }

            let pid = pid_t(pidRaw)
            guard pid != ourPID, !isAppleSystemProcess(pid) else { continue }

            let ownerName = info[kCGWindowOwnerName] as? String ?? "Unknown"
            let screenWidth = NSScreen.main?.frame.width ?? 1470
            let restorePos = loadPosition(for: ownerName)
                          ?? CGPoint(x: screenWidth * 0.4, y: 0)

            restoreViaAX(pid: pid, to: restorePos)
            clearPosition(for: ownerName)
            print("TidyBar: rescued \(ownerName) → \(restorePos)")
        }
    }

    private func restoreViaAX(pid: pid_t, to destination: CGPoint) {
        let axApp = AXUIElementCreateApplication(pid)
        var windowsRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(axApp, kAXWindowsAttribute as CFString, &windowsRef) == .success,
              let windows = windowsRef as? [AXUIElement] else { return }

        for axWindow in windows {
            var posRef: CFTypeRef?
            guard AXUIElementCopyAttributeValue(axWindow, kAXPositionAttribute as CFString, &posRef) == .success,
                  let val = posRef, CFGetTypeID(val) == AXValueGetTypeID() else { continue }
            var currentPos = CGPoint.zero
            AXValueGetValue(val as! AXValue, .cgPoint, &currentPos)
            guard currentPos.x < -1000 else { continue }

            var dest = destination
            if let destVal = AXValueCreate(.cgPoint, &dest) {
                AXUIElementSetAttributeValue(axWindow, kAXPositionAttribute as CFString, destVal)
            }
            break
        }
    }

    // MARK: - UserDefaults (for rescue only)

    private let positionKeyPrefix = "tidybar.pos."

    private func loadPosition(for name: String) -> CGPoint? {
        guard let d = UserDefaults.standard.dictionary(forKey: positionKeyPrefix + name) as? [String: Double],
              let x = d["x"], let y = d["y"] else { return nil }
        return CGPoint(x: x, y: y)
    }

    private func clearPosition(for name: String) {
        UserDefaults.standard.removeObject(forKey: positionKeyPrefix + name)
    }

    // MARK: - Helpers

    private func isAppleSystemProcess(_ pid: pid_t) -> Bool {
        NSRunningApplication(processIdentifier: pid)?
            .bundleIdentifier?.hasPrefix("com.apple.") ?? false
    }

    private func isInMenuBarRegion(frame: CGRect) -> Bool {
        for screen in NSScreen.screens {
            let totalHeight = NSScreen.screens.reduce(0.0) { max($0, $1.frame.maxY) }
            let screenTopCG = totalHeight - screen.frame.maxY
            let menuBarRect = CGRect(x: screen.frame.minX, y: screenTopCG,
                                    width: screen.frame.width, height: 40)
            if menuBarRect.contains(CGPoint(x: frame.midX, y: frame.midY)) { return true }
        }
        return false
    }
}
