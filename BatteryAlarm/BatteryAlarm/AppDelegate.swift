import Cocoa
import UserNotifications

class AppDelegate: NSObject, NSApplicationDelegate {

    var statusBarController: StatusBarController!
    var batteryMonitor: BatteryMonitor!
    var alarmManager: AlarmManager!

    private var highAlarmActive = false
    private var lowAlarmActive = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide the Dock icon / app switcher entry — this is a menu-bar-only app.
        
        NSApp.setActivationPolicy(.accessory)

        alarmManager = AlarmManager()
        alarmManager.requestNotificationAuthorization()

        batteryMonitor = BatteryMonitor()
        statusBarController = StatusBarController(batteryMonitor: batteryMonitor, alarmManager: alarmManager)

        batteryMonitor.onUpdate = { [weak self] info in
            self?.statusBarController.updateStatus(with: info)
            self?.evaluateAlarmConditions(info: info)
        }

        batteryMonitor.startMonitoring()

        // Respect the saved "launch at login" preference on first run.
        if SettingsManager.shared.launchAtLogin {
            LaunchAtLoginManager.setEnabled(true)
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        batteryMonitor.stopMonitoring()
        alarmManager.stopAllAlarms()
    }

    /// Core alarm logic:
    /// - "High" alarm: charger is connected AND battery is at/above the high threshold -> tell user to unplug.
    /// - "Low" alarm: charger is NOT connected AND battery is at/below the low threshold -> tell user to plug in.
    /// Each alarm repeats on a timer until the opposite condition becomes true.
    private func evaluateAlarmConditions(info: BatteryInfo) {
        let settings = SettingsManager.shared

        if info.isPluggedIn && info.currentCapacity >= settings.highThreshold {
            if !highAlarmActive {
                highAlarmActive = true
                alarmManager.startRepeatingAlarm(
                    message: "Battery is at \(info.currentCapacity)%. Please disconnect the charger.",
                    identifier: .high
                )
            }
        } else if highAlarmActive {
            highAlarmActive = false
            alarmManager.stopAlarm(identifier: .high)
        }

        if !info.isPluggedIn && info.currentCapacity <= settings.lowThreshold {
            if !lowAlarmActive {
                lowAlarmActive = true
                alarmManager.startRepeatingAlarm(
                    message: "Battery is at \(info.currentCapacity)%. Please connect the charger.",
                    identifier: .low
                )
            }
        } else if lowAlarmActive {
            lowAlarmActive = false
            alarmManager.stopAlarm(identifier: .low)
        }
    }
}
