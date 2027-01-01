//
//  BatteryStore.swift
//  eul
//
//  Created by Gao Sun on 2020/8/7.
//  Copyright © 2020 Gao Sun. All rights reserved.
//

import Foundation
import SharedLibrary
import WidgetKit

class BatteryStore: ObservableObject, Refreshable {
    var io = Info.Battery()

    @Published var isValid = true

    @Published var acPowered = false
    @Published var charged = false
    @Published var charging = false
    @Published var capacity = 0
    @Published var maxCapacity = 0
    @Published var designCapacity = 0
    @Published var cycleCount = 0
    @Published var timeRemaining = "∞"
    @Published var chargePercent: Double?
    @Published var powerWatts: Double?

    var charge: Double {
        isValid ? (chargePercent ?? io.currentCharge) : .nan
    }

    var health: Double {
        guard isValid, designCapacity > 0, maxCapacity > 0 else {
            return .nan
        }
        return min(Double(maxCapacity) / Double(designCapacity), 1.0)
    }

    @objc func refresh() {
        io = Info.Battery()

        guard let snapshot = BatteryReader.read() else {
            isValid = false
            timeRemaining = "N/A"
            chargePercent = nil
            powerWatts = nil
            return
        }

        isValid = true

        acPowered = snapshot.acPowered
        charged = snapshot.isCharged
        charging = snapshot.isCharging
        capacity = snapshot.currentCapacityMah
        maxCapacity = snapshot.maxCapacityMah
        designCapacity = snapshot.designCapacityMah
        cycleCount = snapshot.cycleCount
        timeRemaining = snapshot.timeRemainingFormatted
        chargePercent = snapshot.chargePercent
        powerWatts = snapshot.powerWatts
        writeToContainer()
    }

    func writeToContainer() {
        Container.set(BatteryEntry(
            isCharging: charging, acPowered: acPowered, charge: charge, capacity: capacity, maxCapacity: maxCapacity, designCapacity: designCapacity, cycleCount: cycleCount, condition: io.condition
        ))
        if #available(OSX 11, *) {
            WidgetCenter.shared.reloadTimelines(ofKind: BatteryEntry.kind)
        }
    }

    init() {
        initObserver(for: .StoreShouldRefresh)
        refresh()
    }
}
