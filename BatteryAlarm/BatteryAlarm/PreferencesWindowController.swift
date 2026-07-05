import Cocoa
import SwiftUI

class PreferencesWindowController: NSWindowController {
    convenience init(alarmManager: AlarmManager) {
        let view = PreferencesView(alarmManager: alarmManager)
        let hosting = NSHostingController(rootView: view)
        let window = NSWindow(contentViewController: hosting)
        window.title = "Battery Alarm Preferences"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.setContentSize(NSSize(width: 420, height: 420))
        window.center()
        self.init(window: window)
    }
}
