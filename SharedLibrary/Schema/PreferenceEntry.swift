//
//  PreferenceEntry.swift
//  eul
//
//  Created by Gao Sun on 2020/11/7.
//  Copyright © 2020 Gao Sun. All rights reserved.
//

import SwiftUI

public struct PreferenceEntry: SharedEntry {
    public init(temperatureUnit: TemperatureUnit = TemperatureUnit.celius, appearanceMode: String = "auto") {
        self.temperatureUnit = temperatureUnit
        self.appearanceMode = appearanceMode
    }

    public static let containerKey = "PreferenceEntry"

    public var temperatureUnit = TemperatureUnit.celius
    public var appearanceMode = "auto"

    private enum CodingKeys: String, CodingKey {
        case temperatureUnit
        case appearanceMode
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        temperatureUnit = try container.decodeIfPresent(TemperatureUnit.self, forKey: .temperatureUnit) ?? .celius
        appearanceMode = try container.decodeIfPresent(String.self, forKey: .appearanceMode) ?? "auto"
    }

    public var colorScheme: SwiftUI.ColorScheme? {
        switch appearanceMode {
        case "dark": return .dark
        case "light": return .light
        default: return nil
        }
    }
}
