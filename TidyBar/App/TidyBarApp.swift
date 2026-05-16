import AppKit

@main
final class TidyBarApp: NSObject, NSApplicationDelegate {

    private var statusBarController: StatusBarController?

    // Static reference prevents ARC from releasing the delegate while NSApp holds only a weak ref
    nonisolated(unsafe) private static var _self: TidyBarApp?

    static func main() {
        let app = NSApplication.shared
        let delegate = TidyBarApp()
        TidyBarApp._self = delegate
        app.delegate = delegate
        app.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        // Overlay-based hiding doesn't require Accessibility — create immediately
        statusBarController = StatusBarController()
    }

    func applicationWillTerminate(_ notification: Notification) {
        statusBarController?.restoreAll()
    }
}
