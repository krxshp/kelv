//
//  TopStore.swift
//  eul
//
//  Created by Jevon Mao on 1/22/21.
//  Copyright © 2021 Gao Sun. All rights reserved.
//

import Combine
import SwiftUI
import SystemKit

// TO-DO: extract store logic

// MARK: Instance

class TopStore: ObservableObject {
    private var memorySizeMB = System.physicalMemory() * 1024
    private var ramTask: Process?
    private var cpuTask: Process?
    private var cpuActiveCancellable: AnyCancellable?
    private var ramActiveCancellable: AnyCancellable?
    private var ramFirstLoaded = false
    private var cpuFirstLoaded = false

    @ObservedObject var preferenceStore = SharedStore.preference
    @Published var cpuDataAvailable = false
    @Published var ramDataAvailable = false
    @Published var cpuTopProcesses: [ProcessCpuUsage] = []
    @Published var ramTopProcesses: [RamUsage] = []

    func updateRAM(shouldStart: Bool) {
        guard shouldStart else {
            ramTask?.terminate()
            ramTask = nil
            return
        }

        if ramTask != nil {
            Print("ram task already started")
            return
        }

        let refreshRate = preferenceStore.smcRefreshRate
        ramFirstLoaded = false
        ramDataAvailable = false
        ramTopProcesses = []

        // MARK: Parsing command for RAM top processes

        parseTerminalCommand(taskType: .ram, commandString: "top -l 0 -n 6 -stats pid,command,rsize -s \(refreshRate) -orsize 2>/dev/null") { rows in
            let parsed = TopProcessParser.parseRamRows(lines: rows, totalMemoryMB: self.memorySizeMB)
            guard !parsed.isEmpty else {
                return
            }

            let runningApps = NSWorkspace.shared.runningApplications
            let result: [RamUsage] = parsed.prefix(5).map { entry in
                RamUsage(
                    pid: entry.pid,
                    command: Info.getProcessCommand(pid: entry.pid) ?? entry.command,
                    value: entry.percentage,
                    usageAmount: entry.megabytes,
                    runningApp: runningApps.first(where: { $0.processIdentifier == entry.pid })
                )
            }
            DispatchQueue.main.async { [self] in
                ramTopProcesses = result
                if !ramFirstLoaded {
                    ramFirstLoaded = true
                } else if !ramDataAvailable {
                    ramDataAvailable = true
                }
            }
        }
    }

    func updateCPU(shouldStart: Bool) {
        guard shouldStart else {
            cpuTask?.terminate()
            cpuTask = nil
            return
        }

        if cpuTask != nil {
            Print("cpu task already started")
            return
        }

        let refreshRate = preferenceStore.smcRefreshRate
        cpuFirstLoaded = false
        cpuDataAvailable = false
        cpuTopProcesses = []

        // MARK: Parsing command for CPU top processes

        parseTerminalCommand(taskType: .cpu, commandString: "top -l 0 -u -n 5 -stats pid,cpu,command -s \(refreshRate) 2>/dev/null") { rows in
            let parsed = TopProcessParser.parseCpuRows(lines: rows)
            guard !parsed.isEmpty else {
                return
            }

            let runningApps = NSWorkspace.shared.runningApplications
            let result: [ProcessCpuUsage] = parsed.map { entry in
                ProcessCpuUsage(
                    pid: entry.pid,
                    command: Info.getProcessCommand(pid: entry.pid) ?? entry.command,
                    value: entry.cpu,
                    runningApp: runningApps.first(where: { $0.processIdentifier == entry.pid })
                )
            }

            Print("CPU top is updating")
            DispatchQueue.main.async { [self] in
                cpuTopProcesses = result
                if !cpuFirstLoaded {
                    cpuFirstLoaded = true
                } else if !cpuDataAvailable {
                    cpuDataAvailable = true
                }
            }
        }
    }

    init() {
        cpuActiveCancellable = Publishers
            .CombineLatest3(
                preferenceStore.$showCPUTopActivities,
                SharedStore.menuComponents.$activeComponents,
                SharedStore.ui.$menuOpened
            )
            .map {
                $0 && $1.contains(.CPU) && $2
            }
            .sink { [self] in
                updateCPU(shouldStart: $0)
            }

        ramActiveCancellable = Publishers
            .CombineLatest3(
                preferenceStore.$showRAMTopActivities,
                SharedStore.menuComponents.$activeComponents,
                SharedStore.ui.$menuOpened
            )
            .map {
                $0 && $1.contains(.Memory) && $2
            }
            .sink { [self] in
                updateRAM(shouldStart: $0)
            }
    }
}

// MARK: Private Methods

extension TopStore {
    private func parseTerminalCommand(taskType: TaskType, commandString: String, completion: @escaping ([String]) -> Void) {
        let task = shellPipe(commandString) { string in
            let rows = string.split(separator: "\n", omittingEmptySubsequences: false).map { String($0) }
            completion(rows)
        }
        switch taskType {
        case .cpu:
            cpuTask = task
        case .ram:
            ramTask = task
        }
    }
}

// MARK: Types

extension TopStore {
    enum TaskType {
        case cpu
        case ram
    }
}
