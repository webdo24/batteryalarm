//
//  BatteryAlarmApp.swift
//  BatteryAlarm
//
//  Created by Waresul Ahammad on 7/5/26.
//

import SwiftUI

@main
struct BatteryAlarmApp: App {
    // Bridges the classic AppKit delegate into the modern SwiftUI App lifecycle.
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // We don't need a visible window scene since this is a menu-bar-only utility.
        // "Settings" gives us an (unused) scene without creating a normal app window.
        Settings {
            EmptyView()
        }
    }
}
