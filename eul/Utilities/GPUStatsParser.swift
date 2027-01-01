import Foundation

struct GPUDescriptor: Equatable {
    var deviceId: String
    var model: String?
    var vendor: String?
    var cores: String?
}

struct GPUStatistic: Equatable {
    var pciMatch: String?
    var model: String?
    var ioClass: String?
    var usagePercentage: Int
    var temperature: Double?
    var coreClock: Int?
    var memoryClock: Int?
}

enum GPUStatsParser {
    static func parseGPUs(from plistData: Data) -> [GPUDescriptor]? {
        guard
            let plistArray = try? PropertyListSerialization.propertyList(
                from: plistData,
                options: [],
                format: nil
            ) as? [[String: Any]],
            let items = plistArray.first?["_items"] as? [[String: Any]]
        else {
            return nil
        }

        return items.compactMap { item in
            guard (item["sppci_device_type"] as? String) == "spdisplays_gpu" else {
                return nil
            }

            let rawDeviceId = item["spdisplays_device-id"] as? String
            let model = item["sppci_model"] as? String
            guard let resolvedId = rawDeviceId ?? model, !resolvedId.isEmpty else {
                return nil
            }

            let cores = (item["sppci_cores"] as? String) ?? (item["sppci_cores"] as? NSNumber)?.stringValue
            return GPUDescriptor(
                deviceId: resolvedId,
                model: model,
                vendor: item["spdisplays_vendor"] as? String,
                cores: cores
            )
        }
    }

    static func parseStatistics(
        from propertyList: [[String: Any]],
        smcTemperature: Double?
    ) -> [GPUStatistic] {
        propertyList.compactMap { props in
            let pciMatch = (props["IOPCIMatch"] as? String) ?? (props["IOPCIPrimaryMatch"] as? String)
            let model = props["model"] as? String
            let ioClass = props["IOClass"] as? String

            let hasIdentifier = pciMatch != nil
                || model != nil
                || (ioClass?.contains("AGXAccelerator") ?? false)
            guard hasIdentifier else {
                return nil
            }

            guard
                let statistics = props["PerformanceStatistics"] as? [String: Any],
                let usagePercentage = intValue(statistics["Device Utilization %"])
                ?? intValue(statistics["GPU Activity(%)"])
            else {
                return nil
            }

            let temperature = doubleValue(statistics["Temperature(C)"]) ?? smcTemperature

            return GPUStatistic(
                pciMatch: pciMatch,
                model: model,
                ioClass: ioClass,
                usagePercentage: usagePercentage,
                temperature: temperature,
                coreClock: intValue(statistics["Core Clock(MHz)"]),
                memoryClock: intValue(statistics["Memory Clock(MHz)"])
            )
        }
    }

    static func matchStatistic(
        deviceId: String,
        model: String?,
        vendor: String?,
        in statistics: [GPUStatistic]
    ) -> GPUStatistic? {
        let normalizedId = stripHexPrefix(deviceId).lowercased()
        if !normalizedId.isEmpty,
           let matched = statistics.first(where: {
               guard let pciMatch = $0.pciMatch else { return false }
               return pciMatch.lowercased().contains(normalizedId)
           })
        {
            return matched
        }

        if let model = model, !model.isEmpty {
            let loweredModel = model.lowercased()
            if let matched = statistics.first(where: {
                $0.model?.lowercased() == loweredModel
            }) {
                return matched
            }
        }

        let isAppleGPU = (vendor?.lowercased().contains("apple") ?? false)
            || (model?.lowercased().contains("apple") ?? false)
        if isAppleGPU,
           let matched = statistics.first(where: { $0.pciMatch == nil })
        {
            return matched
        }

        return nil
    }

    private static func stripHexPrefix(_ value: String) -> String {
        if value.lowercased().hasPrefix("0x") {
            return String(value.dropFirst(2))
        }
        return value
    }

    private static func intValue(_ raw: Any?) -> Int? {
        if let value = raw as? Int {
            return value
        }
        if let number = raw as? NSNumber {
            return number.intValue
        }
        return nil
    }

    private static func doubleValue(_ raw: Any?) -> Double? {
        if let value = raw as? Double {
            return value
        }
        if let number = raw as? NSNumber {
            return number.doubleValue
        }
        return nil
    }
}
