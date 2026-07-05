import Foundation
import IOKit

struct BatteryHealthInfo {
    var cycleCount: Int
    var designCapacity: Int
    var maxCapacity: Int
    var currentCapacity: Int
    var condition: String
    var temperature: Double? // Celsius
    var isCharging: Bool

    var healthPercentage: Int {
        guard designCapacity > 0 else { return 0 }
        return Int((Double(maxCapacity) / Double(designCapacity)) * 100.0)
    }
}

enum BatteryHealthReader {
    /// Reads battery health data straight from the IOKit registry (AppleSmartBattery service).
    /// Returns nil on Macs without a battery (e.g. Mac mini, Mac Studio, desktop iMac).
    static func read() -> BatteryHealthInfo? {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        guard service != 0 else { return nil }
        defer { IOObjectRelease(service) }

        var propsRef: Unmanaged<CFMutableDictionary>?
        let result = IORegistryEntryCreateCFProperties(service, &propsRef, kCFAllocatorDefault, 0)
        guard result == KERN_SUCCESS, let props = propsRef?.takeRetainedValue() as? [String: Any] else {
            return nil
        }

        let cycleCount = props["CycleCount"] as? Int ?? 0
        let designCapacity = props["DesignCapacity"] as? Int ?? 0
        let maxCapacity = (props["MaxCapacity"] as? Int) ?? (props["AppleRawMaxCapacity"] as? Int ?? 0)
        let currentCapacity = (props["CurrentCapacity"] as? Int) ?? (props["AppleRawCurrentCapacity"] as? Int ?? 0)
        let isCharging = props["IsCharging"] as? Bool ?? false
        let rawTemp = props["Temperature"] as? Int
        let temperature = rawTemp.map { Double($0) / 100.0 } // reported in hundredths of a degree C

        let healthRatio = designCapacity > 0 ? Double(maxCapacity) / Double(designCapacity) : 1.0
        let condition: String
        switch healthRatio {
        case 0.8...: condition = "Normal"
        case 0.6..<0.8: condition = "Service Recommended"
        default: condition = "Replace Battery"
        }

        return BatteryHealthInfo(
            cycleCount: cycleCount,
            designCapacity: designCapacity,
            maxCapacity: maxCapacity,
            currentCapacity: currentCapacity,
            condition: condition,
            temperature: temperature,
            isCharging: isCharging
        )
    }
}
