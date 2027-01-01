//
//  LineChart.swift
//  eul
//
//  Created by Gao Sun on 2020/11/8.
//  Copyright © 2020 Gao Sun. All rights reserved.
//

import SwiftUI

struct LineChart: View {
    static var defaultMaxPointCount = 10
    static let minimumLineHeight: CGFloat = 0.5

    var points: [Double] = []
    var maxPointCount = defaultMaxPointCount
    var maximumPoint: Double = 100
    var minimumPoint: Double = 0
    var frame = CGSize(width: (AppDelegate.statusBarHeight - 4) * 1.75, height: AppDelegate.statusBarHeight - 4)

    var stepX: CGFloat {
        guard maxPointCount > 1 else {
            return frame.width
        }
        return frame.width / (CGFloat(maxPointCount) - 1)
    }

    func getY(_ value: Double) -> CGFloat {
        guard maximumPoint > minimumPoint, value.isFinite else {
            return 0
        }
        let ratio = (value - minimumPoint) / (maximumPoint - minimumPoint)
        let clamped = min(max(ratio, 0), 1)
        return CGFloat(clamped) * frame.height
    }

    private var finitePoints: [Double] {
        points.filter(\.isFinite)
    }

    // Catmull-Rom spline implementation (pure Swift) to avoid SpriteKit allocations.
    func path() -> Path {
        let validPoints = finitePoints
        let n = validPoints.count
        guard n > 1 else {
            return Path()
        }

        let yPoints = validPoints.map { getY($0) }
        let maxX = stepX * CGFloat(n - 1)
        let sampleStep: CGFloat = 1.0

        var path = Path()
        var didMove = false

        func catmullRom(_ p0: CGFloat, _ p1: CGFloat, _ p2: CGFloat, _ p3: CGFloat, _ t: CGFloat) -> CGFloat {
            let t2 = t * t
            let t3 = t2 * t
            return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
        }

        for i in 0..<(n - 1) {
            let x1 = stepX * CGFloat(i)
            let x2 = stepX * CGFloat(i + 1)
            let segLen = x2 - x1

            let p0 = i - 1 >= 0 ? yPoints[i - 1] : yPoints[i]
            let p1 = yPoints[i]
            let p2 = yPoints[i + 1]
            let p3 = i + 2 < n ? yPoints[i + 2] : yPoints[i + 1]

            let samples = max(1, Int(ceil(segLen / sampleStep)))
            for s in 0..<samples {
                let t = CGFloat(s) / CGFloat(samples)
                let rawY = catmullRom(p0, p1, p2, p3, t)
                let y = min(max(LineChart.minimumLineHeight, rawY), frame.height)
                let pt = CGPoint(x: x1 + t * segLen, y: y)
                if !didMove {
                    path.move(to: pt)
                    didMove = true
                } else {
                    path.addLine(to: pt)
                }
            }
        }

        let lastY = min(max(LineChart.minimumLineHeight, yPoints.last ?? 0), frame.height)
        let last = CGPoint(x: maxX, y: lastY)
        if !didMove {
            path.move(to: last)
        } else {
            path.addLine(to: last)
        }

        return path
    }

    func closedPath() -> Path {
        let validPoints = finitePoints
        guard validPoints.count > 1 else {
            return Path()
        }

        var path = self.path()

        path.addLine(to: CGPoint(x: stepX * CGFloat(validPoints.count - 1), y: 0))
        path.addLine(to: CGPoint.zero)
        path.closeSubpath()

        return path
    }

    var body: some View {
        ZStack {
            Group {
                closedPath()
                    .fill(Color.text)
                path()
                    .stroke(Color.text, style: StrokeStyle(lineWidth: LineChart.minimumLineHeight, lineJoin: .round))
            }
            .rotationEffect(.degrees(180), anchor: .center)
            .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        .frame(width: frame.width, height: frame.height, alignment: .center)
    }
}

struct LineChart_Preview: PreviewProvider {
    static var previews: LineChart {
        LineChart(points: [10, 10, 10, 20, 20, 20, 30, 30, 30, 80])
    }
}
