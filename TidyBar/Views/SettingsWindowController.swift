import AppKit
import ServiceManagement
import SwiftUI

@MainActor
final class SettingsWindowController: NSWindowController {

    convenience init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 280),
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

// Stores a SwiftUI Color as "r,g,b,a" in UserDefaults via @AppStorage
struct StorableColor: RawRepresentable {
    var color: Color

    init(_ color: Color = Color(nsColor: .windowBackgroundColor)) {
        self.color = color
    }

    init?(rawValue: String) {
        let parts = rawValue.split(separator: ",").compactMap { Double($0) }
        guard parts.count == 4 else { return nil }
        color = Color(red: parts[0], green: parts[1], blue: parts[2], opacity: parts[3])
    }

    var rawValue: String {
        let ns = NSColor(color).usingColorSpace(.sRGB)
               ?? NSColor(color)
        return "\(ns.redComponent),\(ns.greenComponent),\(ns.blueComponent),\(ns.alphaComponent)"
    }
}

private struct SettingsView: View {
    @State private var launchAtLogin = false
    @AppStorage("overflowStartX") private var overflowStartX: Double = 400
    @AppStorage("overlayColor") private var storedColor = StorableColor()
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
                VStack(alignment: .leading, spacing: 12) {
                    ColorPicker(
                        "Color",
                        selection: Binding(
                            get: { storedColor.color },
                            set: { storedColor = StorableColor($0) }
                        ),
                        supportsOpacity: true
                    )

                    Divider()

                    VStack(alignment: .leading, spacing: 4) {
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

                }
                .padding(.vertical, 4)
            }

            Spacer()
        }
        .padding()
        .frame(width: 420, height: 360)
        .onAppear {
            launchAtLogin = SMAppService.mainApp.status == .enabled
            keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                switch event.keyCode {
                case 123: overflowStartX = max(100, overflowStartX - 10); return nil
                case 124: overflowStartX = min(900, overflowStartX + 10); return nil
                default: return event
                }
            }
        }
        .onDisappear {
            if let m = keyMonitor { NSEvent.removeMonitor(m); keyMonitor = nil }
        }
    }
}
