import AppKit
import ApplicationServices

@MainActor
final class PermissionsManager {

    private var pollingTimer: Timer?
    private var promptWindowController: PermissionPromptWindowController?

    func checkAndRequestIfNeeded(completion: @escaping @MainActor @Sendable (Bool) -> Void) {
        if AXIsProcessTrusted() {
            completion(true)
            return
        }

        // Show the onboarding window
        promptWindowController = PermissionPromptWindowController()
        promptWindowController?.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)

        // Use the string literal directly — kAXTrustedCheckOptionPrompt is "AXTrustedCheckOptionPrompt"
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)

        // Poll until the user grants access
        pollingTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                if AXIsProcessTrusted() {
                    self?.pollingTimer?.invalidate()
                    self?.pollingTimer = nil
                    self?.promptWindowController?.close()
                    self?.promptWindowController = nil
                    completion(true)
                }
            }
        }
    }
}
