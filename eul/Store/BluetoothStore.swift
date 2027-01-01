//
//  BluetoothStore.swift
//  eul
//
//  Created by Gao Sun on 2021/1/18.
//  Copyright © 2021 Gao Sun. All rights reserved.
//

import Foundation

class BluetoothStore: ObservableObject {
    private let queue = DispatchQueue(label: "kelv.bluetooth", qos: .utility)
    private var cache = BluetoothCache(ttl: 30)
    private var isFetching = false

    @Published var devices: [BluetoothDevice] = []

    func fetch(force: Bool = false) {
        let now = ProcessInfo.processInfo.systemUptime
        if !force, cache.isFresh(at: now) {
            devices = Self.toModels(cache.cachedDevices)
            return
        }
        guard !isFetching else {
            return
        }
        isFetching = true

        // system_profiler can take a while with many paired devices; keep it off the main thread.
        queue.async { [weak self] in
            let parsed = Self.readConnectedDevices()
            let finishedAt = ProcessInfo.processInfo.systemUptime
            DispatchQueue.main.async {
                guard let self = self else {
                    return
                }
                self.isFetching = false
                self.cache.update(devices: parsed, at: finishedAt)
                self.devices = Self.toModels(parsed)
            }
        }
    }

    private static func toModels(_ infos: [BluetoothDeviceInfo]) -> [BluetoothDevice] {
        infos.map { info in
            BluetoothDevice(
                name: info.name,
                address: info.address,
                batteryLevel: info.batteryPercent.map { "\($0)%" },
                batteryLevelLeft: info.batteryPercentLeft.map { "\($0)%" },
                batteryLevelRight: info.batteryPercentRight.map { "\($0)%" },
                batteryLevelCase: info.batteryPercentCase.map { "\($0)%" }
            )
        }
    }

    private static func readConnectedDevices() -> [BluetoothDeviceInfo] {
        guard let data = shellData(["system_profiler SPBluetoothDataType -json"]) else {
            return []
        }
        return BluetoothParser.parseConnectedDevices(from: data)
    }
}
