import Foundation

struct BluetoothDeviceInfo: Identifiable, Equatable {
    let name: String
    let address: String
    let batteryPercent: Int?
    let batteryPercentLeft: Int?
    let batteryPercentRight: Int?
    let batteryPercentCase: Int?

    var id: String {
        address.isEmpty ? name : address
    }

    var hasBattery: Bool {
        batteryPercent != nil
            || batteryPercentLeft != nil
            || batteryPercentRight != nil
            || batteryPercentCase != nil
    }
}

struct BluetoothCache {
    let ttl: TimeInterval
    private(set) var lastFetchUptime: TimeInterval?
    private(set) var cachedDevices: [BluetoothDeviceInfo] = []

    init(ttl: TimeInterval = 30.0) {
        self.ttl = ttl
    }

    func isFresh(at now: TimeInterval) -> Bool {
        guard let last = lastFetchUptime else {
            return false
        }
        return now >= last && (now - last) < ttl
    }

    mutating func update(devices: [BluetoothDeviceInfo], at now: TimeInterval) {
        cachedDevices = devices
        lastFetchUptime = now
    }

    mutating func invalidate() {
        lastFetchUptime = nil
    }
}

enum BluetoothParser {
    static func parsePercentage(_ value: Any?) -> Int? {
        guard let value = value else {
            return nil
        }
        if value is Bool {
            return nil
        }
        if let intValue = value as? Int {
            return (0...100).contains(intValue) ? intValue : nil
        }
        if let doubleValue = value as? Double {
            guard doubleValue.isFinite else {
                return nil
            }
            if doubleValue >= 0, doubleValue <= 1 {
                return Int((doubleValue * 100).rounded())
            }
            if doubleValue > 1, doubleValue <= 100 {
                return Int(doubleValue.rounded())
            }
            return nil
        }
        if let number = value as? NSNumber {
            return parsePercentage(number.doubleValue)
        }
        if let rawString = value as? String {
            let trimmed = rawString
                .replacingOccurrences(of: "%", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, let parsed = Double(trimmed), parsed.isFinite else {
                return nil
            }
            if parsed >= 0, parsed <= 100 {
                return Int(parsed.rounded())
            }
            return nil
        }
        return nil
    }

    static func parseConnectedDevices(from jsonData: Data) -> [BluetoothDeviceInfo] {
        guard
            let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
            let btArray = json["SPBluetoothDataType"] as? [[String: Any]],
            let first = btArray.first,
            let connected = first["device_connected"] as? [[String: Any]]
        else {
            return []
        }

        return connected.compactMap { dict in
            guard
                let entry = dict.first,
                let props = entry.value as? [String: Any]
            else {
                return nil
            }

            let address = (props["device_address"] as? String) ?? ""
            let mainBattery = parsePercentage(props["device_batteryLevelMain"])
                ?? parsePercentage(props["device_batteryLevel"])
            let leftBattery = parsePercentage(props["device_batteryLevelLeft"])
            let rightBattery = parsePercentage(props["device_batteryLevelRight"])
            let caseBattery = parsePercentage(props["device_batteryLevelCase"])

            return BluetoothDeviceInfo(
                name: entry.key,
                address: address,
                batteryPercent: mainBattery,
                batteryPercentLeft: leftBattery,
                batteryPercentRight: rightBattery,
                batteryPercentCase: caseBattery
            )
        }
    }
}
