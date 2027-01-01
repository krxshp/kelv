//
//  DiskStore.swift
//  eul
//
//  Created by Gao Sun on 2020/11/1.
//  Copyright © 2020 Gao Sun. All rights reserved.
//

import Combine
import Foundation
import SharedLibrary
import SwiftUI

class DiskStore: ObservableObject, Refreshable {
    private var activeCancellable: AnyCancellable?

    @ObservedObject var componentsStore = SharedStore.components
    @ObservedObject var menuComponentsStore = SharedStore.menuComponents
    var config: EulComponentConfig {
        SharedStore.componentConfig[EulComponent.Disk]
    }

    @Published var list: DiskList?

    var selectedDisk: DiskList.Disk? {
        guard config.diskSelection != "" else {
            return nil
        }
        return list?.disks.first(where: { $0.name == config.diskSelection })
    }

    var effectiveDisk: DiskList.Disk? {
        selectedDisk ?? list?.disks.first(where: { $0.isRoot }) ?? list?.disks.first
    }

    var ceilingBytes: UInt64? {
        effectiveDisk?.size
    }

    var freeBytes: UInt64? {
        effectiveDisk?.freeSize
    }

    var usageString: String {
        guard let ceiling = ceilingBytes, let free = freeBytes else {
            return "N/A"
        }
        return ByteUnit(DiskUsageCalculator.usedBytes(size: ceiling, freeSize: free), kilo: 1000).readable
    }

    var usagePercentageString: String {
        guard
            let ceiling = ceilingBytes,
            let free = freeBytes,
            let ratio = DiskUsageCalculator.usageRatio(size: ceiling, freeSize: free)
        else {
            return "N/A"
        }
        return ratio.percentageString
    }

    var freeString: String {
        guard let free = freeBytes else {
            return "N/A"
        }
        return ByteUnit(free, kilo: 1000).readable
    }

    var totalString: String {
        guard let ceiling = ceilingBytes else {
            return "N/A"
        }
        return ByteUnit(ceiling, kilo: 1000).readable
    }

    @objc func refresh() {
        guard
            componentsStore.activeComponents.contains(.Disk)
            || menuComponentsStore.activeComponents.contains(.Disk)
        else {
            return
        }

        let volumes = DiskUsageCalculator.readMountedVolumes()
        list = volumes.isEmpty ? nil : DiskList(disks: volumes.map {
            DiskList.Disk(
                name: $0.name,
                path: $0.path,
                size: $0.size,
                freeSize: $0.freeSize,
                isEjectable: $0.isEjectable,
                isRoot: $0.isRoot
            )
        })
    }

    init() {
        initObserver(for: .StoreShouldRefresh)
        // refresh immediately to prevent "N/A"
        activeCancellable = Publishers
            .CombineLatest(componentsStore.$activeComponents, menuComponentsStore.$activeComponents)
            .sink { _ in
                DispatchQueue.main.async {
                    self.refresh()
                }
            }
    }
}
