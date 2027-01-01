import Foundation
import IOKit

struct BatterySnapshot: Equatable {
    let acPowered: Bool
    let isCharging: Bool
    let isCharged: Bool
    let chargePercent: Double
    let currentCapacityMah: Int
    let maxCapacityMah: Int
    let designCapacityMah: Int
    let cycleCount: Int
    let timeRemainingMinutes: Int?
    let voltageMillivolts: Int?
    let amperageMilliamps: Int?
    let powerWatts: Double?

    var health: Double? {
        guard designCapacityMah > 0, maxCapacityMah > 0 else {
            return nil
        }
        return min(Double(maxCapacityMah) / Double(designCapacityMah), 1.0)
    }

    var timeRemainingFormatted: String {
        if acPowered {
            return "∞"
        }
        guard let minutes = timeRemainingMinutes else {
            return "N/A"
        }
        return String(format: "%d:%02d", minutes / 60, minutes % 60)
    }
}

enum BatteryReader {
    static func parse(properties: [String: Any]) -> BatterySnapshot? {
        if let installed = boolValue(properties["BatteryInstalled"]), !installed {
            return nil
        }

        let batteryData = properties["BatteryData"] as? [String: Any]
        let topMax = positiveInt(properties["MaxCapacity"]) ?? 0
        let topCurrent = nonNegativeInt(properties["CurrentCapacity"]) ?? 0

        let designCapacityMah = positiveInt(properties["DesignCapacity"])
            ?? positiveInt(batteryData?["DesignCapacity"])
            ?? 0

        let maxCapacityMah = positiveInt(properties["AppleRawMaxCapacity"])
            ?? positiveInt(properties["NominalChargeCapacity"])
            ?? positiveInt(batteryData?["NominalChargeCapacity"])
            ?? positiveInt(batteryData?["FullChargeCapacity"])
            ?? (topMax > 100 ? topMax : 0)

        let currentCapacityMah = nonNegativeInt(properties["AppleRawCurrentCapacity"])
            ?? nonNegativeInt(batteryData?["RemainingCapacity"])
            ?? (topMax > 100 ? topCurrent : 0)

        if properties["BatteryInstalled"] == nil, topMax == 0, maxCapacityMah == 0 {
            return nil
        }

        let chargePercent: Double
        if topMax > 0 {
            chargePercent = min(max(Double(topCurrent) / Double(topMax), 0), 1)
        } else if maxCapacityMah > 0 {
            chargePercent = min(max(Double(currentCapacityMah) / Double(maxCapacityMah), 0), 1)
        } else {
            chargePercent = 0
        }

        let rawMinutes = nonNegativeInt(properties["TimeRemaining"])
            ?? nonNegativeInt(properties["AvgTimeToEmpty"])
        let timeRemainingMinutes: Int?
        if let minutes = rawMinutes, minutes >= 0, minutes < 65535 {
            timeRemainingMinutes = minutes
        } else {
            timeRemainingMinutes = nil
        }

        let voltage = positiveInt(properties["Voltage"])
        let amperage = signedInt(properties["InstantAmperage"])
            ?? signedInt(properties["Amperage"])
        let powerWatts: Double?
        if let voltage = voltage, let amperage = amperage {
            powerWatts = Double(voltage) * Double(amperage) / 1_000_000.0
        } else {
            powerWatts = nil
        }

        return BatterySnapshot(
            acPowered: boolValue(properties["ExternalConnected"]) ?? false,
            isCharging: boolValue(properties["IsCharging"]) ?? false,
            isCharged: boolValue(properties["FullyCharged"]) ?? false,
            chargePercent: chargePercent,
            currentCapacityMah: currentCapacityMah,
            maxCapacityMah: maxCapacityMah,
            designCapacityMah: designCapacityMah,
            cycleCount: nonNegativeInt(properties["CycleCount"]) ?? 0,
            timeRemainingMinutes: timeRemainingMinutes,
            voltageMillivolts: voltage,
            amperageMilliamps: amperage,
            powerWatts: powerWatts
        )
    }

    static func read() -> BatterySnapshot? {
        let service = IOServiceGetMatchingService(
            kIOMainPortDefault,
            IOServiceMatching("AppleSmartBattery")
        )
        guard service != 0 else {
            return nil
        }
        defer {
            IOObjectRelease(service)
        }

        var cfProperties: Unmanaged<CFMutableDictionary>?
        guard
            IORegistryEntryCreateCFProperties(service, &cfProperties, kCFAllocatorDefault, 0) == kIOReturnSuccess,
            let properties = cfProperties?.takeRetainedValue() as? [String: Any]
        else {
            return nil
        }

        return parse(properties: properties)
    }

    private static func boolValue(_ raw: Any?) -> Bool? {
        if let value = raw as? Bool {
            return value
        }
        if let number = raw as? NSNumber {
            return number.boolValue
        }
        return nil
    }

    private static func nonNegativeInt(_ raw: Any?) -> Int? {
        guard let value = signedInt(raw), value >= 0 else {
            return nil
        }
        return value
    }

    private static func positiveInt(_ raw: Any?) -> Int? {
        guard let value = signedInt(raw), value > 0 else {
            return nil
        }
        return value
    }

    private static func signedInt(_ raw: Any?) -> Int? {
        if raw is Bool {
            return nil
        }
        if let value = raw as? Int {
            return value
        }
        if let value = raw as? Int64 {
            return Int(exactly: value)
        }
        if let value = raw as? UInt64 {
            return Int(exactly: Int64(bitPattern: value))
        }
        if let number = raw as? NSNumber {
            return Int(exactly: Int64(bitPattern: number.uint64Value))
        }
        return nil
    }
}
