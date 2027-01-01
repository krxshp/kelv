//
//  NetworkTopStore.swift
//  eul
//
//  Created by Gao Sun on 2020/10/17.
//  Copyright © 2020 Gao Sun. All rights reserved.
//

import AppKit
import Combine
import SwiftUI

class NetworkTopStore: ObservableObject {
    struct NetworkSpeed: CustomStringConvertible {
        var inSpeedInByte: Double = 0
        var outSpeedInByte: Double = 0

        var totalSpeedInByte: Double {
            inSpeedInByte + outSpeedInByte
        }

        var description: String {
            fatalError("not implemented")
        }
    }

    struct ProcessNetworkUsage: ProcessUsage {
        typealias T = NetworkSpeed
        let pid: Int
        let command: String
        let value: NetworkSpeed
        let runningApp: NSRunningApplication?
    }

    private let queue = DispatchQueue(label: "kelv.networkTop", qos: .utility)
    private var isSampling = false
    private var parser = NetworkTopParser()
    private var timer: Timer?
    private var activeCancellable: AnyCancellable?
    @ObservedObject var preferenceStore = SharedStore.preference
    @Published var processes: [ProcessNetworkUsage] = []

    private var interval: Int {
        preferenceStore.networkRefreshRate
    }

    var totalSpeed: NetworkSpeed {
        processes.reduce(into: NetworkSpeed()) { result, usage in
            result.inSpeedInByte += usage.value.inSpeedInByte
            result.outSpeedInByte += usage.value.outSpeedInByte
        }
    }

    private func run() {
        guard !isSampling else {
            return
        }
        isSampling = true

        queue.async { [weak self] in
            guard let self = self else {
                return
            }

            defer {
                DispatchQueue.main.async {
                    self.isSampling = false
                }
            }

            guard let string = shell("nettop -L 1 -P -x -J bytes_in,bytes_out") else {
                print("unable to fetch network activity, please make sure nettop is available")
                return
            }

            let timestamp = ProcessInfo.processInfo.systemUptime
            let entries = self.parser.parse(csv: string, timestamp: timestamp)
            let resolved: [(entry: NetworkTopEntry, command: String)] = entries.prefix(5).map { entry in
                let command = Info.getProcessCommand(pid: entry.pid) ?? entry.processName
                return (entry: entry, command: command)
            }

            Print("network top is updating")
            DispatchQueue.main.async { [weak self] in
                guard let self = self, self.timer != nil else {
                    return
                }
                let runningApps = NSWorkspace.shared.runningApplications
                self.processes = resolved.map { item in
                    ProcessNetworkUsage(
                        pid: item.entry.pid,
                        command: item.command,
                        value: NetworkSpeed(
                            inSpeedInByte: item.entry.inBytesPerSecond,
                            outSpeedInByte: item.entry.outBytesPerSecond
                        ),
                        runningApp: runningApps.first(where: { $0.processIdentifier == item.entry.pid })
                    )
                }
            }
        }
    }

    func update(shouldStart: Bool) {
        guard shouldStart else {
            timer?.invalidate()
            timer = nil
            processes = []
            queue.async { [weak self] in
                self?.parser.reset()
            }
            return
        }

        if timer != nil {
            Print("network task already started")
            return
        }

        processes = []
        queue.async { [weak self] in
            self?.parser.reset()
        }

        let timer = Timer.scheduledTimer(withTimeInterval: Double(interval), repeats: true) { [weak self] _ in
            self?.run()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    init() {
        activeCancellable = Publishers
            .CombineLatest3(
                preferenceStore.$showNetworkTopActivities,
                SharedStore.menuComponents.$activeComponents,
                SharedStore.ui.$menuOpened
            )
            .map {
                $0 && $1.contains(.Network) && $2
            }
            .sink { [self] in
                update(shouldStart: $0)
            }
    }
}
