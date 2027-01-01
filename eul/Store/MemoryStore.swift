//
//  MemoryStore.swift
//  eul
//
//  Created by Gao Sun on 2020/6/29.
//  Copyright © 2020 Gao Sun. All rights reserved.
//

import Foundation
import SharedLibrary
import WidgetKit

class MemoryStore: ObservableObject, Refreshable {
    @Published var free: Double = 0
    @Published var active: Double = 0
    @Published var inactive: Double = 0
    @Published var wired: Double = 0
    @Published var compressed: Double = 0
    @Published var appMemory: Double = 0
    @Published var cachedFiles: Double = 0
    @Published var physicalTotal: Double = 0
    @Published var pressureLevel: MemoryPressureLevel = .unknown
    @Published var temp: Double?
    @Published var usageHistory: [Double] = []

    var used: Double {
        appMemory + wired + compressed
    }

    var usedPercentage: Double {
        guard total > 0, total.isFinite, used.isFinite else {
            return 0
        }
        return min(max(used / total * 100, 0), 100)
    }

    var usedPercentageString: String {
        guard total > 0, total.isFinite, used.isFinite else {
            return "N/A"
        }
        return (used / total).percentageString
    }

    var total: Double {
        physicalTotal > 0 ? physicalTotal : (free + inactive + active + wired + compressed)
    }

    var allFree: Double {
        max(total - used, 0)
    }

    var allFreePercentage: Double {
        guard total > 0, total.isFinite else {
            return 0
        }
        return allFree / total * 100
    }

    var freeString: String {
        allFree.memoryString
    }

    var usedString: String {
        used.memoryString
    }

    @objc func refresh() {
        temp = SmcControl.shared.memoryProximityTemperature
        guard let snapshot = MemoryUsageSampler.sample() else {
            return
        }

        free = snapshot.free
        active = snapshot.active
        inactive = snapshot.inactive
        wired = snapshot.wired
        compressed = snapshot.compressed
        appMemory = snapshot.appMemory
        cachedFiles = snapshot.cachedFiles
        physicalTotal = snapshot.total
        pressureLevel = snapshot.pressureLevel

        if let percentage = snapshot.usedPercentage, percentage.isFinite {
            usageHistory = (usageHistory + [percentage]).suffix(LineChart.defaultMaxPointCount)
        }
        writeToContainer()
    }

    func writeToContainer() {
        Container.set(MemoryEntry(used: used, total: total, temp: temp))
        if #available(OSX 11, *) {
            WidgetCenter.shared.reloadTimelines(ofKind: MemoryEntry.kind)
        }
    }

    init() {
        initObserver(for: .StoreShouldRefresh)
    }
}
