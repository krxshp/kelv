import XCTest

final class BatteryReaderTests: XCTestCase {
    func testAppleSiliconNestedBatteryDataAvoidsTwoPercentHealthBug() throws {
        let props: [String: Any] = [
            "BatteryInstalled": true,
            "CurrentCapacity": 79,
            "MaxCapacity": 100,
            "CycleCount": 209,
            "ExternalConnected": false,
            "IsCharging": false,
            "FullyCharged": false,
            "TimeRemaining": 277,
            "Voltage": 12108,
            "InstantAmperage": UInt64(18_446_744_073_709_549_619),
            "BatteryData": [
                "DesignCapacity": 6249,
                "FullChargeCapacity": 5606,
                "NominalChargeCapacity": 5758,
                "RemainingCapacity": 4223,
            ],
        ]

        let snapshot = try XCTUnwrap(BatteryReader.parse(properties: props))
        XCTAssertEqual(snapshot.chargePercent, 0.79, accuracy: 0.0001)
        XCTAssertEqual(snapshot.currentCapacityMah, 4223)
        XCTAssertEqual(snapshot.maxCapacityMah, 5758)
        XCTAssertEqual(snapshot.designCapacityMah, 6249)
        XCTAssertEqual(try XCTUnwrap(snapshot.health), 5758.0 / 6249.0, accuracy: 0.0001)
        XCTAssertEqual(snapshot.cycleCount, 209)
        XCTAssertEqual(snapshot.timeRemainingFormatted, "4:37")
        XCTAssertEqual(snapshot.amperageMilliamps, -1997)
        XCTAssertLessThan(try XCTUnwrap(snapshot.powerWatts), 0)
    }

    func testAppleSiliconTopLevelRawCapacity() throws {
        let props: [String: Any] = [
            "BatteryInstalled": 1,
            "CurrentCapacity": 50,
            "MaxCapacity": 100,
            "AppleRawCurrentCapacity": 2800,
            "AppleRawMaxCapacity": 5500,
            "DesignCapacity": 6000,
            "ExternalConnected": 1,
            "IsCharging": 1,
            "FullyCharged": 0,
        ]
        let snapshot = try XCTUnwrap(BatteryReader.parse(properties: props))
        XCTAssertEqual(snapshot.currentCapacityMah, 2800)
        XCTAssertEqual(snapshot.maxCapacityMah, 5500)
        XCTAssertEqual(snapshot.designCapacityMah, 6000)
        XCTAssertEqual(try XCTUnwrap(snapshot.health), 5500.0 / 6000.0, accuracy: 0.0001)
        XCTAssertEqual(snapshot.timeRemainingFormatted, "∞")
        XCTAssertTrue(snapshot.acPowered)
        XCTAssertTrue(snapshot.isCharging)
    }

    func testIntelTopLevelMilliampHours() throws {
        let props: [String: Any] = [
            "BatteryInstalled": true,
            "CurrentCapacity": 4000,
            "MaxCapacity": 5000,
            "DesignCapacity": 5100,
            "ExternalConnected": false,
            "TimeRemaining": 120,
        ]
        let snapshot = try XCTUnwrap(BatteryReader.parse(properties: props))
        XCTAssertEqual(snapshot.chargePercent, 0.8, accuracy: 0.0001)
        XCTAssertEqual(snapshot.currentCapacityMah, 4000)
        XCTAssertEqual(snapshot.maxCapacityMah, 5000)
        XCTAssertEqual(try XCTUnwrap(snapshot.health), 5000.0 / 5100.0, accuracy: 0.0001)
        XCTAssertEqual(snapshot.timeRemainingFormatted, "2:00")
    }

    func testDesktopMacWithoutBatteryReturnsNil() {
        XCTAssertNil(BatteryReader.parse(properties: ["BatteryInstalled": false]))
        XCTAssertNil(BatteryReader.parse(properties: ["BatteryInstalled": 0]))
        XCTAssertNil(BatteryReader.parse(properties: [:]))
    }

    func testUnknownTimeRemainingSentinelReturnsNA() throws {
        let props: [String: Any] = [
            "BatteryInstalled": true,
            "CurrentCapacity": 80,
            "MaxCapacity": 100,
            "ExternalConnected": false,
            "TimeRemaining": 65535,
        ]
        let snapshot = try XCTUnwrap(BatteryReader.parse(properties: props))
        XCTAssertNil(snapshot.timeRemainingMinutes)
        XCTAssertEqual(snapshot.timeRemainingFormatted, "N/A")
        XCTAssertNil(snapshot.health)
    }

    func testLiveBatterySnapshotIfPresent() throws {
        guard let snapshot = BatteryReader.read() else {
            return
        }
        let health = try XCTUnwrap(snapshot.health)
        XCTAssertGreaterThan(health, 0.5)
        XCTAssertLessThanOrEqual(health, 1.0)
        XCTAssertGreaterThan(snapshot.cycleCount, 0)
    }
}
