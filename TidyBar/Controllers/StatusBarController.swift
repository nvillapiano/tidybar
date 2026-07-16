import AppKit

@MainActor
final class StatusBarController {

    private let statusItem: NSStatusItem
    private let itemManager: MenuBarItemManager
    private let overlay = MenuBarOverlayWindow()
    private var isOverflowHidden = false
    private var settingsController: SettingsWindowController?
    private var defaultsObserver: NSObjectProtocol?

    init() {
        itemManager = MenuBarItemManager()
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        configureButton()
        observeSettings()

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.itemManager.startupDiscovery()
            print("TidyBar: found \(self?.itemManager.discoveredItems.count ?? 0) item(s)")
        }
    }

    private func configureButton() {
        guard let button = statusItem.button else { return }
        button.title = "‹"
        button.font = NSFont.systemFont(ofSize: 15, weight: .medium)
        button.action = #selector(handleClick)
        button.target = self
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        button.toolTip = "TidyBar — click to hide/show, right-click for options"
    }

    // Refresh the overlay live whenever color or left-edge changes in Settings
    private func observeSettings() {
        defaultsObserver = NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in self?.refreshOverlayIfShowing() }
        }
    }

    private func refreshOverlayIfShowing() {
        guard isOverflowHidden,
              let toggleX = statusItem.button?.window?.frame.origin.x else { return }
        let startX = itemManager.leftmostItemX(onScreenContaining: toggleX) ?? overflowStartX
        overlay.show(from: startX, to: toggleX)
    }

    @objc private func handleClick() {
        guard let event = NSApp.currentEvent else { return }
        if event.type == .rightMouseUp {
            showContextMenu()
        } else {
            performToggle()
        }
    }

    private func performToggle() {
        guard let toggleX = statusItem.button?.window?.frame.origin.x else { return }

        if isOverflowHidden {
            overlay.hide()
            statusItem.button?.title = "‹"
        } else {
            let startX = itemManager.leftmostItemX(onScreenContaining: toggleX) ?? overflowStartX
            overlay.show(from: startX, to: toggleX)
            statusItem.button?.title = "›"
        }

        isOverflowHidden.toggle()
    }

    private var overflowStartX: CGFloat {
        let stored = UserDefaults.standard.double(forKey: "overflowStartX")
        return stored > 0 ? CGFloat(stored) : 400
    }

    // MARK: - Context menu

    private func showContextMenu() {
        let menu = NSMenu()

        menu.addItem(NSMenuItem(
            title: isOverflowHidden ? "Show Icons" : "Hide Icons",
            action: #selector(menuToggle),
            keyEquivalent: ""
        ))
        menu.addItem(.separator())

        menu.addItem(NSMenuItem(
            title: "Settings…",
            action: #selector(menuSettings),
            keyEquivalent: ","
        ))
        menu.addItem(.separator())

        menu.addItem(NSMenuItem(
            title: "About TidyBar",
            action: #selector(menuAbout),
            keyEquivalent: ""
        ))
        menu.addItem(.separator())

        menu.addItem(NSMenuItem(
            title: "Quit TidyBar",
            action: #selector(menuQuit),
            keyEquivalent: "q"
        ))

        for item in menu.items { item.target = self }
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func menuToggle() { performToggle() }

    @objc private func menuSettings() {
        if settingsController == nil {
            settingsController = SettingsWindowController()
        }
        settingsController?.showAndActivate()
    }

    @objc private func menuAbout() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(options: [
            .credits: NSAttributedString(
                string: "A lightweight menubar manager.\n\nHides the icons to the left of the ‹ chevron behind a solid overlay — click to reveal, click again to hide. Customize the overlay color and position in Settings.",
                attributes: [
                    .font: NSFont.systemFont(ofSize: NSFont.smallSystemFontSize),
                    .foregroundColor: NSColor.secondaryLabelColor
                ]
            )
        ])
    }

    @objc private func menuQuit() { NSApp.terminate(nil) }

    // MARK: - Lifecycle

    func restoreAll() {
        overlay.hide()
        statusItem.button?.title = "‹"
        isOverflowHidden = false
    }
}
