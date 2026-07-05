import SwiftUI
import AppKit

struct PreferencesView: View {
    let alarmManager: AlarmManager

    @State private var highThreshold: Double = Double(SettingsManager.shared.highThreshold)
    @State private var lowThreshold: Double = Double(SettingsManager.shared.lowThreshold)
    @State private var repeatInterval: Double = SettingsManager.shared.repeatInterval
    @State private var soundName: String = SettingsManager.shared.soundPath
        .map { URL(fileURLWithPath: $0).lastPathComponent } ?? "System Default"
    @State private var isMuted: Bool = SettingsManager.shared.isMuted

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {

            VStack(alignment: .leading, spacing: 6) {
                Text("Alert when charged above \(Int(highThreshold))%")
                    .font(.headline)
                Slider(value: $highThreshold, in: 50...100, step: 1) { editing in
                    if !editing { SettingsManager.shared.highThreshold = Int(highThreshold) }
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Alert when battery drops below \(Int(lowThreshold))%")
                    .font(.headline)
                Slider(value: $lowThreshold, in: 1...50, step: 1) { editing in
                    if !editing { SettingsManager.shared.lowThreshold = Int(lowThreshold) }
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Repeat alarm every \(Int(repeatInterval)) seconds")
                    .font(.headline)
                Slider(value: $repeatInterval, in: 10...300, step: 5) { editing in
                    if !editing { SettingsManager.shared.repeatInterval = repeatInterval }
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("Alarm Sound").font(.headline)
                HStack {
                    Text(soundName)
                        .foregroundColor(.secondary)
                    Spacer()
                    Button("Choose…") { chooseSound() }
                    Button("Test") { alarmManager.testSound() }
                }
            }

            Toggle("Mute all alarms", isOn: $isMuted)
                .onChange(of: isMuted) { newValue in
                    SettingsManager.shared.isMuted = newValue
                }

            Spacer()
        }
        .padding(20)
        .frame(width: 400)
    }

    private func chooseSound() {
        let panel = NSOpenPanel()
        panel.allowedFileTypes = ["mp3", "wav", "aiff", "m4a", "caf"]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        if panel.runModal() == .OK, let url = panel.url {
            SettingsManager.shared.soundPath = url.path
            soundName = url.lastPathComponent
        }
    }
}
