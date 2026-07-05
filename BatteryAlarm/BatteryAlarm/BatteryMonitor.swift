import Foundation
import IOKit.ps

struct BatteryInfo {
    var currentCapacity: Int   // percentage 0-100
    var isPluggedIn: Bool      // true whenever connected to AC power (even if "full" and no longer actively charging)
    var isCharging: Bool       // true only while actively charging
    var timeToFull: Int?
    var timeToEmpty: Int?
}

class BatteryMonitor {

    var onUpdate: ((BatteryInfo) -> Void)?

    private var runLoopSource: Unmanaged<CFRunLoopSource>?
    private var pollTimer: Timer?

    func startMonitoring() {
        registerForPowerSourceNotifications()
        // Poll periodically as a safety net in addition to the IOKit change notification.
        pollTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.refresh()
        }
        refresh()
    }

    func stopMonitoring() {
        pollTimer?.invalidate()
        pollTimer = nil
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source.takeUnretainedValue(), .defaultMode)
        }
    }

    private func registerForPowerSourceNotifications() {
        let context = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        let callback: IOPowerSourceCallbackType = { context in
            guard let context = context else { return }
            let mySelf = Unmanaged<BatteryMonitor>.fromOpaque(context).takeUnretainedValue()
            mySelf.refresh()
        }
        if let source = IOPSNotificationCreateRunLoopSource(callback, context) {
            runLoopSource = source
            CFRunLoopAddSource(CFRunLoopGetCurrent(), source.takeUnretainedValue(), .defaultMode)
        }
    }

    func refresh() {
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue() else { return }
        guard let sourcesArray = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef],
              let source = sourcesArray.first else { return }
        guard let description = IOPSGetPowerSourceDescription(snapshot, source)?.takeUnretainedValue() as? [String: Any] else {
            return
        }

        let currentCapacity = description[kIOPSCurrentCapacityKey] as? Int ?? 0
        let maxCapacity = description[kIOPSMaxCapacityKey] as? Int ?? 100
        let percentage = maxCapacity > 0 ? Int((Double(currentCapacity) / Double(maxCapacity)) * 100.0) : currentCapacity

        let powerState = description[kIOPSPowerSourceStateKey] as? String
        let isPluggedIn = (powerState == kIOPSACPowerValue)
        let isCharging = description[kIOPSIsChargingKey] as? Bool ?? false

        let info = BatteryInfo(
            currentCapacity: percentage,
            isPluggedIn: isPluggedIn,
            isCharging: isCharging,
            timeToFull: description[kIOPSTimeToFullChargeKey] as? Int,
            timeToEmpty: description[kIOPSTimeToEmptyKey] as? Int
        )

        DispatchQueue.main.async { [weak self] in
            self?.onUpdate?(info)
        }
    }
}
