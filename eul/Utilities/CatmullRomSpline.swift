import CoreGraphics
import Foundation

enum CatmullRomSpline {
    static func interpolate(_ p0: CGFloat, _ p1: CGFloat, _ p2: CGFloat, _ p3: CGFloat, _ t: CGFloat) -> CGFloat {
        let t2 = t * t
        let t3 = t2 * t
        return 0.5 * (
            (2.0 * p1)
                + (-p0 + p2) * t
                + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
                + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
        )
    }

    static func samplePoints(
        values: [Double],
        frame: CGSize,
        maxPointCount: Int,
        minimumPoint: Double,
        maximumPoint: Double,
        minimumLineHeight: CGFloat,
        sampleStep: CGFloat = 1.0
    ) -> [CGPoint] {
        let validValues = values.filter(\.isFinite)
        let n = validValues.count
        guard
            n > 1,
            maxPointCount > 1,
            maximumPoint > minimumPoint,
            frame.width > 0,
            frame.height > 0,
            sampleStep > 0
        else {
            return []
        }

        let stepX = frame.width / (CGFloat(maxPointCount) - 1)
        let lowerBound = min(minimumLineHeight, frame.height)
        let yPoints: [CGFloat] = validValues.map { value in
            let ratio = (value - minimumPoint) / (maximumPoint - minimumPoint)
            let clamped = min(max(ratio, 0), 1)
            return CGFloat(clamped) * frame.height
        }

        var result: [CGPoint] = []
        let maxX = stepX * CGFloat(n - 1)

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
                let rawY = interpolate(p0, p1, p2, p3, t)
                let y = min(max(lowerBound, rawY), frame.height)
                result.append(CGPoint(x: x1 + t * segLen, y: y))
            }
        }

        let lastY = min(max(lowerBound, yPoints.last ?? 0), frame.height)
        result.append(CGPoint(x: maxX, y: lastY))
        return result
    }
}
