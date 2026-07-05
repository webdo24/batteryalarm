import Cocoa

class StatusBarController {

    private let statusItem: NSStatusItem
    private let batteryMonitor: BatteryMonitor
    private let alarmManager: AlarmManager

    private var preferencesWindowController: PreferencesWindowController?
    private var batteryHealthWindowController: BatteryHealthWindowController?

    private var muteMenuItem: NSMenuItem!
    private var launchAtLoginMenuItem: NSMenuItem!

    init(batteryMonitor: BatteryMonitor, alarmManager: AlarmManager) {
        self.batteryMonitor = batteryMonitor
        self.alarmManager = alarmManager
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        setupMenu()
    }

    private func setupMenu() {
        let menu = NSMenu()

        muteMenuItem = NSMenuItem(title: "Mute Alarms", action: #selector(toggleMute), keyEquivalent: "")
        muteMenuItem.target = self
        muteMenuItem.state = SettingsManager.shared.isMuted ? .on : .off
        menu.addItem(muteMenuItem)

        menu.addItem(NSMenuItem.separator())

        let prefsItem = NSMenuItem(title: "Preferences…", action: #selector(openPreferences), keyEquivalent: ",")
        prefsItem.target = self
        menu.addItem(prefsItem)

        let healthItem = NSMenuItem(title: "Battery Health…", action: #selector(openBatteryHealth), keyEquivalent: "")
        healthItem.target = self
        menu.addItem(healthItem)

        launchAtLoginMenuItem = NSMenuItem(title: "Start at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        launchAtLoginMenuItem.target = self
        launchAtLoginMenuItem.state = SettingsManager.shared.launchAtLogin ? .on : .off
        menu.addItem(launchAtLoginMenuItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit Battery Alarm", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    /// Updates the menu bar icon + percentage text. Uses SF Symbols set as template images,
    /// so they automatically render correctly in both Light and Dark Mode.
    func updateStatus(with info: BatteryInfo) {
        guard let button = statusItem.button else { return }

        let symbolName = batterySymbolName(for: info)
        let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: "Battery")
        image?.isTemplate = true // key line for correct Dark Mode / Light Mode tinting

        button.image = image
        button.title = " \(info.currentCapacity)%"
    }

    private func batterySymbolName(for info: BatteryInfo) -> String {
        if info.isPluggedIn {
            return "battery.100.bolt"
        }
        switch info.currentCapacity {
        case 0...10: return "battery.0"
        case 11...35: return "battery.25"
        case 36...60: return "battery.50"
        case 61...85: return "battery.75"
        default: return "battery.100"
        }
    }

    @objc private func toggleMute() {
        SettingsManager.shared.isMuted.toggle()
        muteMenuItem.state = SettingsManager.shared.isMuted ? .on : .off
    }

    @objc private func toggleLaunchAtLogin() {
        let newValue = !SettingsManager.shared.launchAtLogin
        SettingsManager.shared.launchAtLogin = newValue
        launchAtLoginMenuItem.state = newValue ? .on : .off
        LaunchAtLoginManager.setEnabled(newValue)
    }

    @objc private func openPreferences() {
        if preferencesWindowController == nil {
            preferencesWindowController = PreferencesWindowController(alarmManager: alarmManager)
        }
        preferencesWindowController?.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func openBatteryHealth() {
        if batteryHealthWindowController == nil {
            batteryHealthWindowController = BatteryHealthWindowController()
        }
        batteryHealthWindowController?.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
