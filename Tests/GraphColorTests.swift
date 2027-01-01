import XCTest

final class GraphColorTests: XCTestCase {
    func testAllPresetsExposeExpectedLabelsAndHexCodes() {
        XCTAssertEqual(GraphColorPreset.allCases.count, 5)
        XCTAssertNil(GraphColorPreset.monochrome.hex)
        XCTAssertEqual(GraphColorPreset.red.hex, "e03a3e")
        XCTAssertEqual(GraphColorPreset.blue.hex, "009ddc")
        XCTAssertEqual(GraphColorPreset.orange.hex, "f6821f")
        XCTAssertEqual(GraphColorPreset.yellow.hex, "fcb827")

        for preset in GraphColorPreset.allCases {
            XCTAssertFalse(preset.label.isEmpty)
        }
    }

    func testResolveDefaultsToMonochromeForMissingOrUnknownValue() {
        XCTAssertEqual(GraphColorPreset.resolve(rawValue: nil), .monochrome)
        XCTAssertEqual(GraphColorPreset.resolve(rawValue: ""), .monochrome)
        XCTAssertEqual(GraphColorPreset.resolve(rawValue: "purple"), .monochrome)
        XCTAssertEqual(GraphColorPreset.resolve(rawValue: "blue"), .blue)
    }
}
