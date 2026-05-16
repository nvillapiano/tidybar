import AppKit
import ServiceManagement
import SwiftUI

@MainActor
final class SettingsWindowController: NSWindowController {

    convenience init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 300),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "TidyBar Settings"
        window.contentViewController = NSHostingController(rootView: SettingsView())
        window.center()
        self.init(window: window)
    }

    func showAndActivate() {
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}

private struct SettingsView: View {
    @State private var launchAtLogin = false
    @AppStorage("overflowStartX") private var overflowStartX: Double = 400
    @State private var keyMonitor: Any?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            GroupBox("General") {
                Toggle("Launch at Login", isOn: $launchAtLogin)
                    .padding(.vertical, 4)
                    .onChange(of: launchAtLogin) { enabled in
                        do {
                            if enabled {
                                try SMAppService.mainApp.register()
                            } else {
                                try SMAppService.mainApp.unregister()
                            }
                        } catch {
                            print("TidyBar: launch-at-login error: \(error)")
                        }
                    }
            }

            GroupBox("Overlay") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Left edge")
                        Spacer()
                        Text("\(Int(overflowStartX)) px")
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                    Slider(value: $overflowStartX, in: 100...900, step: 10)
                    Text("← → keys nudge by 10 px. Increase if app menus get covered.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            GroupBox("About") {
                LabeledContent("Version", value: Bundle.main.shortVersion)
                    .padding(.vertical, 4)
            }

            Spacer()
        }
        .padding()
        .frame(width: 420, height: 300)
        .onAppear {
            launchAtLogin = SMAppService.mainApp.status == .enabled
            keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                switch event.keyCode {
                case 123: // ←
                    overflowStartX = max(100, overflowStartX - 10)
                    return nil
                case 124: // →
                    overflowStartX = min(900, overflowStartX + 10)
                    return nil
                default:
                    return event
                }
            }
        }
        .onDisappear {
            if let m = keyMonitor { NSEvent.removeMonitor(m); keyMonitor = nil }
        }
    }
}

private extension Bundle {
    var shortVersion: String {
        infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
    }
}
