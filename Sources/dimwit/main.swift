import AppKit
import Carbon.HIToolbox
import ServiceManagement

@MainActor
final class StatusMenu: NSObject, NSMenuDelegate {
    private let dimmer: Dimmer
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let levels: [Double] = [0.3, 0.5, 0.7, 0.85]

    init(dimmer: Dimmer) {
        self.dimmer = dimmer
        super.init()
        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.delegate = self
        item.menu = menu
        refreshIcon()
    }

    func refreshIcon() {
        let symbol = dimmer.enabled ? "circle.lefthalf.filled" : "circle"
        item.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: "dimwit")
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        let toggle = add(to: menu, "Dim inactive screens", #selector(toggleEnabled), on: dimmer.enabled)
        toggle.keyEquivalent = "d"
        toggle.keyEquivalentModifierMask = [.control, .option, .command]
        add(to: menu, "Follow mouse", #selector(toggleFollowMouse), on: dimmer.followMouse)
        for (title, shares) in [("Mouse screen lights up too", true), ("Mouse screen takes over", false)] {
            let entry = add(to: menu, title, #selector(pickMouseMode(_:)), on: dimmer.mouseSharesLight == shares)
            entry.representedObject = shares
            entry.indentationLevel = 1
            entry.isEnabled = dimmer.followMouse
        }

        let levelMenu = NSMenu()
        for level in levels {
            let entry = add(to: levelMenu, "\(Int(level * 100))%", #selector(pickLevel(_:)), on: abs(dimmer.level - level) < 0.01)
            entry.representedObject = level
        }
        let levelItem = NSMenuItem(title: "Dim level", action: nil, keyEquivalent: "")
        levelItem.submenu = levelMenu
        menu.addItem(levelItem)

        menu.addItem(.separator())
        add(to: menu, "Launch at login", #selector(toggleLaunchAtLogin), on: SMAppService.mainApp.status == .enabled)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit dimwit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    @discardableResult
    private func add(to menu: NSMenu, _ title: String, _ action: Selector, on: Bool) -> NSMenuItem {
        let entry = NSMenuItem(title: title, action: action, keyEquivalent: "")
        entry.target = self
        entry.state = on ? .on : .off
        menu.addItem(entry)
        return entry
    }

    @objc func toggleEnabled() {
        dimmer.enabled.toggle()
        refreshIcon()
    }

    @objc private func toggleFollowMouse() {
        dimmer.followMouse.toggle()
    }

    @objc private func pickMouseMode(_ sender: NSMenuItem) {
        guard let shares = sender.representedObject as? Bool else { return }
        dimmer.mouseSharesLight = shares
    }

    @objc private func pickLevel(_ sender: NSMenuItem) {
        guard let level = sender.representedObject as? Double else { return }
        dimmer.level = level
    }

    @objc private func toggleLaunchAtLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            let alert = NSAlert()
            alert.messageText = "Couldn't change launch at login"
            alert.informativeText = "\(error.localizedDescription)\n\nLaunch at login only works when dimwit runs from dimwit.app (make install)."
            alert.runModal()
        }
    }
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)

    let dimmer = Dimmer()
    let menu = StatusMenu(dimmer: dimmer)
    let hotKey = HotKey(keyCode: kVK_ANSI_D, modifiers: controlKey | optionKey | cmdKey) {
        menu.toggleEnabled()
    }

    dimmer.start()
    withExtendedLifetime((menu, hotKey)) {
        app.run()
    }
}
