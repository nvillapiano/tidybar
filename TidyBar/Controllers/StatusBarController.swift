import AppKit

@MainActor
final class StatusBarController {

    private let statusItem: NSStatusItem
    let itemManager: MenuBarItemManager
    private var isOverflowHidden = false

    init() {
        itemManager = MenuBarItemManager()
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        configureButton()

        // Delay initial discovery so our own status item has time to appear in CGWindowList
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            self?.itemManager.discoverMenuBarWindows()
        }
    }

    private func configureButton() {
        guard let button = statusItem.button else { return }
        button.title = "‹"
        button.font = NSFont.systemFont(ofSize: 15, weight: .medium)
        button.action = #selector(handleToggle)
        button.target = self
        button.toolTip = "TidyBar — click to hide/show menubar icons"
    }

    @objc private func handleToggle() {
        // Re-discover on each toggle to catch new or removed items
        itemManager.discoverMenuBarWindows()
        let overflowItems = itemManager.itemsInOverflowZone()

        if isOverflowHidden {
            itemManager.showItems(overflowItems)
            statusItem.button?.title = "‹"
        } else {
            itemManager.hideItems(overflowItems)
            statusItem.button?.title = "›"
        }
        isOverflowHidden.toggle()
    }
}
