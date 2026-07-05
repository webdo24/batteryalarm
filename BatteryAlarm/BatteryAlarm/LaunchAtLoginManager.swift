import Foundation
import ServiceManagement

enum LaunchAtLoginManager {
    static func setEnabled(_ enabled: Bool) {
        if #available(macOS 13.0, *) {
            do {
                if enabled {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                print("Failed to update login item: \(error)")
            }
        } else {
            // SMAppService requires macOS 13+. On earlier macOS versions, ask the user
            // to add the app manually via System Preferences > Users & Groups > Login Items.
            print("Automatic login item registration requires macOS 13 or later. " +
                  "On this version of macOS, add Battery Alarm manually under " +
                  "System Preferences > Users & Groups > Login Items.")
        }
    }
}
