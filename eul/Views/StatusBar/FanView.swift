//
//  FanView.swift
//  eul
//
//  Created by Gao Sun on 2020/6/27.
//  Copyright © 2020 Gao Sun. All rights reserved.
//

import SwiftUI

struct FanView: View {
    @EnvironmentObject var fanStore: FanStore
    @EnvironmentObject var componentConfigStore: ComponentConfigStore
    @EnvironmentObject var textStore: ComponentsStore<FanTextComponent>

    var config: EulComponentConfig {
        componentConfigStore[.Fan]
    }

    var averageRpm: String {
        let speeds = fanStore.fans.compactMap { $0.currentSpeed }
        guard !speeds.isEmpty else {
            return "N/A"
        }
        return "\(speeds.reduce(0) { $0 + $1 } / speeds.count) rpm"
    }

    var texts: [String] {
        textStore.activeComponents.map { component in
            if component.isAverage {
                return averageRpm
            }
            return fanStore.fans.first(where: { $0.id == component.id })?.currentSpeedString ?? "N/A"
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            if config.showIcon {
                Image("Fan")
                    .resizable()
                    .frame(width: 13, height: 13)
            }
            if textStore.showComponents {
                StatusBarTextView(texts: texts)
                    .stableWidth()
            }
        }
    }
}
