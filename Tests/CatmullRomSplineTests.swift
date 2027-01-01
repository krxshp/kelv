import CoreGraphics
import XCTest

final class CatmullRomSplineTests: XCTestCase {
    private let chartFrame = CGSize(width: 40, height: 18)

    func testEmptySingleAndInvalidConfigReturnEmpty() {
        XCTAssertTrue(
            CatmullRomSpline.samplePoints(
                values: [],
                frame: chartFrame,
                maxPointCount: 10,
                minimumPoint: 0,
                maximumPoint: 100,
                minimumLineHeight: 0.5
            ).isEmpty
        )
        XCTAssertTrue(
            CatmullRomSpline.samplePoints(
                values: [50],
                frame: chartFrame,
                maxPointCount: 10,
                minimumPoint: 0,
                maximumPoint: 100,
                minimumLineHeight: 0.5
            ).isEmpty
        )
        XCTAssertTrue(
            CatmullRomSpline.samplePoints(
                values: [10, 20],
                frame: chartFrame,
                maxPointCount: 1,
                minimumPoint: 0,
                maximumPoint: 100,
                minimumLineHeight: 0.5
            ).isEmpty
        )
        XCTAssertTrue(
            CatmullRomSpline.samplePoints(
                values: [10, 20],
                frame: chartFrame,
                maxPointCount: 10,
                minimumPoint: 100,
                maximumPoint: 100,
                minimumLineHeight: 0.5
            ).isEmpty
        )
    }

    func testFiltersNonFiniteValuesAndKeepsFlatLineConstant() throws {
        let points = CatmullRomSpline.samplePoints(
            values: [50, .nan, 50, .infinity, 50],
            frame: chartFrame,
            maxPointCount: 5,
            minimumPoint: 0,
            maximumPoint: 100,
            minimumLineHeight: 0.5
        )
        XCTAssertFalse(points.isEmpty)
        for pt in points {
            XCTAssertEqual(pt.y, 9.0, accuracy: 0.0001)
        }
        XCTAssertEqual(try XCTUnwrap(points.first).x, 0, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(points.last).x, 20, accuracy: 0.0001)
    }

    func testClampsOvershootToMinimumLineHeightAndFrameHeight() {
        let points = CatmullRomSpline.samplePoints(
            values: [0, 0, 100, 100, 0, 0],
            frame: chartFrame,
            maxPointCount: 6,
            minimumPoint: 0,
            maximumPoint: 100,
            minimumLineHeight: 0.5
        )
        XCTAssertFalse(points.isEmpty)
        for pt in points {
            XCTAssertGreaterThanOrEqual(pt.y, 0.5)
            XCTAssertLessThanOrEqual(pt.y, chartFrame.height)
        }
    }

    func testRampEndpointsMatchStartAndEnd() throws {
        let points = CatmullRomSpline.samplePoints(
            values: [0, 50, 100],
            frame: chartFrame,
            maxPointCount: 3,
            minimumPoint: 0,
            maximumPoint: 100,
            minimumLineHeight: 0.5
        )
        XCTAssertEqual(try XCTUnwrap(points.first).x, 0, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(points.first).y, 0.5, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(points.last).x, chartFrame.width, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(points.last).y, chartFrame.height, accuracy: 0.0001)
    }
}
