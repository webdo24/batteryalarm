import Cocoa
import SwiftUI

class BatteryHealthWindowController: NSWindowController {
    convenience init() {
        let view = BatteryHealthView()
        let hosting = NSHostingController(rootView: view)
        let window = NSWindow(contentViewController: hosting)
        window.title = "Battery Health"
        window.styleMask = [.titled, .closable]
        window.setContentSize(NSSize(width: 320, height: 280))
        window.center()
        self.init(window: window)
    }
}

struct BatteryHealthView: View {
    @State private var info: BatteryHealthInfo?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let info = info {
                Text("Battery Health").font(.title3).bold()
                Divider()
                row("Condition", info.condition)
                row("Health", "\(info.healthPercentage)%")
                row("Cycle Count", "\(info.cycleCount)")
                row("Design Capacity", "\(info.designCapacity) mAh")
                row("Max Capacity", "\(info.maxCapacity) mAh")
                if let temp = info.temperature {
                    row("Temperature", String(format: "%.1f °C", temp))
                }
                row("Charging", info.isCharging ? "Yes" : "No")
            } else {
                Text("Battery health information is not available on this Mac.")
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(20)
        .frame(width: 300)
        .onAppear {
            info = BatteryHealthReader.read()
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundColor(.secondary)
            Spacer()
            Text(value)
        }
    }
}
