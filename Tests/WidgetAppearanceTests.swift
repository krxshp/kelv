import SwiftUI
import XCTest

final class WidgetAppearanceTests: XCTestCase {
    func testColorSchemeMapping() {
        XCTAssertEqual(PreferenceEntry(appearanceMode: "dark").colorScheme, .dark)
        XCTAssertEqual(PreferenceEntry(appearanceMode: "light").colorScheme, .light)
        XCTAssertNil(PreferenceEntry(appearanceMode: "auto").colorScheme)
        XCTAssertNil(PreferenceEntry(appearanceMode: "unknown").colorScheme)
    }

    func testDecodesLegacyPayloadWithoutAppearanceMode() throws {
        let json = Data("{\"temperatureUnit\":\"fahrenheit\"}".utf8)
        let decoded = try JSONDecoder().decode(PreferenceEntry.self, from: json)
        XCTAssertEqual(decoded.temperatureUnit, .fahrenheit)
        XCTAssertEqual(decoded.appearanceMode, "auto")
        XCTAssertNil(decoded.colorScheme)
    }

    func testRoundTripsAppearanceMode() throws {
        let entry = PreferenceEntry(temperatureUnit: .kelvin, appearanceMode: "dark")
        let data = try JSONEncoder().encode(entry)
        let decoded = try JSONDecoder().decode(PreferenceEntry.self, from: data)
        XCTAssertEqual(decoded.temperatureUnit, .kelvin)
        XCTAssertEqual(decoded.appearanceMode, "dark")
        XCTAssertEqual(decoded.colorScheme, .dark)
    }
}
