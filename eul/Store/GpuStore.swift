//
//  GpuStore.swift
//  eul
//
//  Created by Gao Sun on 2021/1/23.
//  Copyright © 2021 Gao Sun. All rights reserved.
//

import Combine
import Foundation
import SwiftUI

class GpuStore: ObservableObject, Refreshable {
    private var activeCancellable: AnyCancellable?

    @ObservedObject var componentsStore = SharedStore.components
    @ObservedObject var menuComponentsStore = SharedStore.menuComponents

    @Published var gpus = [GPU]()
    @Published var gpuStatistics = [GPU.Statistic]()
    @Published var usageHistory: [Double] = []

    var usageAverage: Double? {
        let stats = gpus.compactMap { getStatistic(for: $0) }
        guard stats.count > 0 else {
            return nil
        }
        return Double(stats.reduce(0) { $0 + $1.usagePercentage }) / Double(stats.count)
    }

    var usageAverageString: String? {
        guard let average = usageAverage else {
            return nil
        }
        return "\(String(format: "%.0f", average))%"
    }

    var temperatureAverage: Double? {
        let temps = gpus.compactMap { getStatistic(for: $0)?.temperature }
        guard temps.count > 0 else {
            return nil
        }
        return temps.reduce(0) { $0 + $1 } / Double(temps.count)
    }

    func getStatistic(for gpu: GPU) -> GPU.Statistic? {
        let candidates = gpuStatistics.map {
            GPUStatistic(
                pciMatch: $0.pciMatch,
                model: $0.model,
                ioClass: $0.ioClass,
                usagePercentage: $0.usagePercentage,
                temperature: $0.temperature,
                coreClock: $0.coreClock,
                memoryClock: $0.memoryClock
            )
        }
        guard let matched = GPUStatsParser.matchStatistic(
            deviceId: gpu.deviceId,
            model: gpu.model,
            vendor: gpu.vendor,
            in: candidates
        ) else {
            return nil
        }
        return GPU.Statistic(
            pciMatch: matched.pciMatch,
            model: matched.model,
            ioClass: matched.ioClass,
            usagePercentage: matched.usagePercentage,
            temperature: matched.temperature,
            coreClock: matched.coreClock,
            memoryClock: matched.memoryClock
        )
    }

    init() {
        gpus = GPU.getGPUs() ?? []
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

    @objc func refresh() {
        guard
            componentsStore.activeComponents.contains(.GPU)
            || menuComponentsStore.activeComponents.contains(.GPU)
        else {
            usageHistory = []
            return
        }

        gpuStatistics = GPU.getInfo() ?? []
        if let average = usageAverage {
            usageHistory = (usageHistory + [average]).suffix(LineChart.defaultMaxPointCount)
        }
    }
}
