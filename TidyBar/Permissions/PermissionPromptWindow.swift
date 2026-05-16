import AppKit
import SwiftUI

final class PermissionPromptWindowController: NSWindowController {

    init() {
        let view = PermissionPromptView()
        let hosting = NSHostingView(rootView: view)
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 440, height: 280),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "TidyBar — Accessibility Access Required"
        window.contentView = hosting
        window.isMovableByWindowBackground = true
        window.center()
        window.level = .floating
        super.init(window: window)
    }

    required init?(coder: NSCoder) { fatalError() }
}

private struct PermissionPromptView: View {
    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 52))
                .foregroundStyle(.tint)

            Text("Accessibility Access Required")
                .font(.title2)
                .fontWeight(.semibold)

            Text("TidyBar needs Accessibility access to move menubar icons.\n\nPlease open **System Settings → Privacy & Security → Accessibility** and enable TidyBar.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Button("Open System Settings") {
                NSWorkspace.shared.open(
                    URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
                )
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(32)
        .frame(width: 440)
    }
}
