//
//  Double.swift
//  eul
//
//  Created by Gao Sun on 2020/9/16.
//  Copyright © 2020 Gao Sun. All rights reserved.
//

import Foundation

public extension Double {
    var percentageString: String {
        (isNaN || isInfinite) ? "N/A" : String(format: "%.0f%%", self * 100)
    }

    var memoryString: String {
        guard isFinite else {
            return "N/A"
        }
        let clamped = max(self, 0)
        return clamped < 1.0 ? String(Int(clamped * 1024.0)) + " MB" : String(format: "%.2f", clamped) + " GB"
    }

    func toFixed(_ decimal: Int) -> String {
        String(format: "%.\(decimal)f", self)
    }

    var zeroOrAbove: Double {
        !isFinite || isLess(than: 0) ? 0 : self
    }
}
