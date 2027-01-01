//
//  NetworkStore.swift
//  eul
//
//  Created by Gao Sun on 2020/8/9.
//  Copyright © 2020 Gao Sun. All rights reserved.
//

import AppKit
import Foundation
import SharedLibrary
import WidgetKit

class NetworkStore: ObservableObject, Refreshable {
    private var networkUsageHasBeenSet = true
    private var speedCalculator = NetworkSpeedCalculator()
    private var wakeObserver: NSObjectProtocol?

    @Published var networkUsage = Info.NetworkUsage(inBytes: 0, outBytes: 0)
    @Published var ports = [Info.NetworkPort]()
    @Published var currentActivePort: Info.NetworkPort?

    @Published var inSpeedInByte: Double = 0
    @Published var outSpeedInByte: Double = 0

    var config: EulComponentConfig {
        SharedStore.componentConfig[EulComponent.Network]
    }

    var inSpeed: String {
        ByteUnit(inSpeedInByte).readable + "/s"
    }

    var outSpeed: String {
        ByteUnit(outSpeedInByte).readable + "/s"
    }

    var autoPortDesscription: String {
        guard let currentActivePort = currentActivePort else {
            return "network.port.auto".localized()
        }

        return "\("network.port.auto".localized()) (\(currentActivePort.device))"
    }

    func resetSampling() {
        speedCalculator.reset()
        inSpeedInByte = 0
        outSpeedInByte = 0
    }

    @objc func refresh() {
        guard networkUsageHasBeenSet else {
            return
        }

        networkUsageHasBeenSet = false

        Info.getNetworkUsage(forDevice: config.networkPortSelection.nilIfEmpty) { [self] current, ports, currentActivePort, device in
            let timestamp = ProcessInfo.processInfo.systemUptime
            let speeds = speedCalculator.sample(
                device: device,
                inBytes: current.inBytes,
                outBytes: current.outBytes,
                timestamp: timestamp
            )

            inSpeedInByte = speeds.inBytesPerSecond
            outSpeedInByte = speeds.outBytesPerSecond
            networkUsage = current
            self.ports = ports
            self.currentActivePort = currentActivePort
            writeToContainer()
            networkUsageHasBeenSet = true
        }
    }

    func writeToContainer() {
        Container.set(NetworkEntry(inSpeedInByte: inSpeedInByte, outSpeedInByte: outSpeedInByte))
        if #available(OSX 11, *) {
            WidgetCenter.shared.reloadTimelines(ofKind: NetworkEntry.kind)
        }
    }

    init() {
        initObserver(for: .NetworkShouldRefresh)
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.resetSampling()
        }
    }

    deinit {
        if let observer = wakeObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(observer)
        }
    }
}
