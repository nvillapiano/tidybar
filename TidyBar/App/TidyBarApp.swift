import AppKit

@main
final class TidyBarApp: NSObject, NSApplicationDelegate {

    private var permissionsManager: PermissionsManager?
    private var statusBarController: StatusBarController?

    static func main() {
        let app = NSApplication.shared
        let delegate = TidyBarApp()
        app.delegate = delegate
        app.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        permissionsManager = PermissionsManager()
        permissionsManager?.checkAndRequestIfNeeded { @MainActor [weak self] granted in
            guard granted else { return }
            self?.statusBarController = StatusBarController()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        // Restore all hidden items so nothing is left stranded off-screen
        statusBarController?.itemManager.showAll()
    }
}
