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
    var color: Color = .text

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
        let sampled = CatmullRomSpline.samplePoints(
            values: points,
            frame: frame,
            maxPointCount: maxPointCount,
            minimumPoint: minimumPoint,
            maximumPoint: maximumPoint,
            minimumLineHeight: LineChart.minimumLineHeight
        )
        guard let first = sampled.first else {
            return Path()
        }

        var path = Path()
        path.move(to: first)
        sampled.dropFirst().forEach {
            path.addLine(to: $0)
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
                    .fill(color.opacity(0.5))
                path()
                    .stroke(color, style: StrokeStyle(lineWidth: LineChart.minimumLineHeight, lineJoin: .round))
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
