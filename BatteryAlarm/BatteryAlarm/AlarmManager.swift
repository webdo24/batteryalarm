import Foundation
import AppKit
import UserNotifications

class AlarmManager {

    enum AlarmID: String {
        case high, low
    }

    private var timers: [AlarmID: Timer] = [:]

    func requestNotificationAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    /// Fires immediately, then repeats every `SettingsManager.shared.repeatInterval` seconds
    /// until `stopAlarm(identifier:)` is called (i.e. until the condition is resolved).
    func startRepeatingAlarm(message: String, identifier: AlarmID) {
        fireAlarm(message: message, identifier: identifier)

        timers[identifier]?.invalidate()
        let interval = SettingsManager.shared.repeatInterval
        let timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.fireAlarm(message: message, identifier: identifier)
        }
        timers[identifier] = timer
    }

    func stopAlarm(identifier: AlarmID) {
        timers[identifier]?.invalidate()
        timers[identifier] = nil
    }

    func stopAllAlarms() {
        timers.values.forEach { $0.invalidate() }
        timers.removeAll()
    }

    private func fireAlarm(message: String, identifier: AlarmID) {
        showNotification(message: message, identifier: identifier)
        guard !SettingsManager.shared.isMuted else { return }
        playSound()
    }

    private func showNotification(message: String, identifier: AlarmID) {
        let content = UNMutableNotificationContent()
        content.title = "Battery Alarm"
        content.body = message
        content.sound = SettingsManager.shared.isMuted ? nil : .default

        let request = UNNotificationRequest(
            identifier: "\(identifier.rawValue)-\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }

    private func playSound() {
        if let path = SettingsManager.shared.soundPath,
           let customSound = NSSound(contentsOfFile: path, byReference: true) {
            customSound.play()
        } else {
            NSSound.beep()
        }
    }

    /// Used by the Preferences window's "Test" button.
    func testSound() {
        playSound()
    }
}
