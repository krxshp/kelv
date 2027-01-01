import XCTest

final class BluetoothParserTests: XCTestCase {
    func testParsesAirPodsAndSingleBatteryDevices() throws {
        let json = """
        {
          "SPBluetoothDataType": [
            {
              "device_connected": [
                {
                  "Test Buds": {
                    "device_address": "00:11:22:33:44:55",
                    "device_batteryLevelLeft": "85%",
                    "device_batteryLevelRight": "90%",
                    "device_batteryLevelCase": "60%"
                  }
                },
                {
                  "Test Keyboard": {
                    "device_address": "AA:BB:CC:DD:EE:FF",
                    "device_batteryLevelMain": "72%"
                  }
                }
              ]
            }
          ]
        }
        """
        let data = try XCTUnwrap(json.data(using: .utf8))
        let devices = BluetoothParser.parseConnectedDevices(from: data)
        XCTAssertEqual(devices.count, 2)

        XCTAssertEqual(devices[0].name, "Test Buds")
        XCTAssertEqual(devices[0].batteryPercentLeft, 85)
        XCTAssertEqual(devices[0].batteryPercentRight, 90)
        XCTAssertEqual(devices[0].batteryPercentCase, 60)
        XCTAssertNil(devices[0].batteryPercent)
        XCTAssertTrue(devices[0].hasBattery)

        XCTAssertEqual(devices[1].name, "Test Keyboard")
        XCTAssertEqual(devices[1].batteryPercent, 72)
        XCTAssertTrue(devices[1].hasBattery)
    }

    func testDeviceWithoutBatteryKeysHasNoBattery() throws {
        let json = """
        {
          "SPBluetoothDataType": [
            {
              "device_connected": [
                {
                  "Test Speaker": {
                    "device_address": "11:22:33:44:55:66",
                    "device_minorType": "Speaker"
                  }
                }
              ]
            }
          ]
        }
        """
        let data = try XCTUnwrap(json.data(using: .utf8))
        let devices = BluetoothParser.parseConnectedDevices(from: data)
        XCTAssertEqual(devices.count, 1)
        XCTAssertFalse(devices[0].hasBattery)
        XCTAssertNil(devices[0].batteryPercent)
    }

    func testEmptyAndMalformedJSONReturnEmptyList() {
        XCTAssertEqual(BluetoothParser.parseConnectedDevices(from: Data()), [])
        XCTAssertEqual(BluetoothParser.parseConnectedDevices(from: Data("not-json".utf8)), [])
        XCTAssertEqual(
            BluetoothParser.parseConnectedDevices(from: Data("{\"SPBluetoothDataType\":[{}]}".utf8)),
            []
        )
    }

    func testParsePercentageHandlesValidAndInvalidValues() {
        XCTAssertEqual(BluetoothParser.parsePercentage("85%"), 85)
        XCTAssertEqual(BluetoothParser.parsePercentage(" 100 "), 100)
        XCTAssertEqual(BluetoothParser.parsePercentage(0.45), 45)
        XCTAssertEqual(BluetoothParser.parsePercentage(75), 75)
        XCTAssertNil(BluetoothParser.parsePercentage("unknown"))
        XCTAssertNil(BluetoothParser.parsePercentage("150%"))
        XCTAssertNil(BluetoothParser.parsePercentage(-1))
        XCTAssertNil(BluetoothParser.parsePercentage(true))
    }

    func testBluetoothCacheTTLFreshnessAndInvalidation() {
        var cache = BluetoothCache(ttl: 30)
        XCTAssertFalse(cache.isFresh(at: 100))

        let device = BluetoothDeviceInfo(
            name: "Mouse",
            address: "00:00:00:00:00:01",
            batteryPercent: 50,
            batteryPercentLeft: nil,
            batteryPercentRight: nil,
            batteryPercentCase: nil
        )
        cache.update(devices: [device], at: 100)
        XCTAssertTrue(cache.isFresh(at: 100))
        XCTAssertTrue(cache.isFresh(at: 129.9))
        XCTAssertFalse(cache.isFresh(at: 130))
        XCTAssertFalse(cache.isFresh(at: 99))

        cache.invalidate()
        XCTAssertFalse(cache.isFresh(at: 105))
    }
}
