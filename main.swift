import Cocoa
import ServiceManagement

let blockedBundleIDs: Set<String> = ["com.apple.Music", "com.apple.iTunes"]

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let defaults = UserDefaults.standard
    private let pausedKey = "Paused"
    private let hiddenKey = "IconHidden"
    private var statusItem: NSStatusItem?

    private var paused: Bool {
        get { defaults.bool(forKey: pausedKey) }
        set { defaults.set(newValue, forKey: pausedKey); updateIcon() }
    }

    private var iconHidden: Bool {
        get { defaults.bool(forKey: hiddenKey) }
        set { defaults.set(newValue, forKey: hiddenKey); applyIconVisibility() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        applyIconVisibility()
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(appLaunched(_:)),
            name: NSWorkspace.didLaunchApplicationNotification, object: nil)
        NSWorkspace.shared.runningApplications.forEach(block)
    }

    // Opening the app again (Finder/Spotlight) while it runs brings the hidden icon back.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        iconHidden = false
        return false
    }

    @objc private func appLaunched(_ note: Notification) {
        if let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication { block(app) }
    }

    private func block(_ app: NSRunningApplication) {
        guard !paused, let id = app.bundleIdentifier, blockedBundleIDs.contains(id) else { return }
        app.forceTerminate()
    }

    private func applyIconVisibility() {
        if iconHidden {
            statusItem.map { NSStatusBar.system.removeStatusItem($0) }
            statusItem = nil
            return
        }
        guard statusItem == nil else { return }
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.image = NSImage(systemSymbolName: "music.note.slash", accessibilityDescription: "MusicBlock")
        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu
        statusItem = item
        updateIcon()
    }

    private func updateIcon() {
        statusItem?.button?.appearsDisabled = paused
        statusItem?.button?.toolTip = paused ? "MusicBlock: paused" : "MusicBlock: blocking Apple Music"
    }

    func menuWillOpen(_ menu: NSMenu) {
        menu.removeAllItems()
        let status = NSMenuItem(title: paused ? "Paused" : "Blocking Apple Music", action: nil, keyEquivalent: "")
        status.isEnabled = false
        menu.addItem(status)
        menu.addItem(.separator())

        addItem(to: menu, "Pause", #selector(togglePause), on: paused)
        addItem(to: menu, "Open at login", #selector(toggleLogin), on: SMAppService.mainApp.status == .enabled)
        addItem(to: menu, "Hide icon (reopen app to show)", #selector(hideIcon), on: false)

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    private func addItem(to menu: NSMenu, _ title: String, _ action: Selector, on: Bool) {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        item.state = on ? .on : .off
        menu.addItem(item)
    }

    @objc private func togglePause() {
        paused.toggle()
        if !paused { NSWorkspace.shared.runningApplications.forEach(block) }
    }

    @objc private func hideIcon() {
        iconHidden = true
    }

    @objc private func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() }
            else { try SMAppService.mainApp.register() }
        } catch {
            NSLog("MusicBlock: login item toggle failed: \(error)")
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
