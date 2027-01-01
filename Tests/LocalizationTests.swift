import XCTest

final class LocalizationTests: XCTestCase {
    private func loadStrings(locale: String) throws -> [String: String] {
        let testFileURL = URL(fileURLWithPath: #filePath)
        let repoRoot = testFileURL.deletingLastPathComponent().deletingLastPathComponent()
        let stringsURL = repoRoot
            .appendingPathComponent("Resource")
            .appendingPathComponent("\(locale).lproj")
            .appendingPathComponent("Localizable.strings")
        let data = try Data(contentsOf: stringsURL)
        let plist = try PropertyListSerialization.propertyList(
            from: data,
            options: [],
            format: nil
        )
        return try XCTUnwrap(plist as? [String: String])
    }

    func testEnglishAndPersianStringsParseAndExposeLanguageName() throws {
        let english = try loadStrings(locale: "en")
        let persian = try loadStrings(locale: "fa")

        XCTAssertEqual(english["language.fa"], "فارسی")
        XCTAssertEqual(persian["language.fa"], "فارسی")
    }

    func testPersianIncludesCoreMonitoringKeys() throws {
        let persian = try loadStrings(locale: "fa")
        for key in ["battery", "cpu.usage", "memory", "network"] {
            let value = try XCTUnwrap(persian[key], "Missing key \(key) in fa.lproj")
            XCTAssertFalse(value.isEmpty, "Empty value for \(key) in fa.lproj")
        }
    }
}
