import XCTest

final class GPUStatsTests: XCTestCase {
    func testParsesAppleSiliconDisplayPlistWithoutDeviceId() throws {
        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <array>
          <dict>
            <key>_items</key>
            <array>
              <dict>
                <key>sppci_device_type</key>
                <string>spdisplays_gpu</string>
                <key>sppci_model</key>
                <string>Apple M4 Pro</string>
                <key>spdisplays_vendor</key>
                <string>sppci_vendor_Apple</string>
                <key>sppci_cores</key>
                <string>16</string>
              </dict>
            </array>
          </dict>
        </array>
        </plist>
        """
        let data = try XCTUnwrap(xml.data(using: .utf8))
        let gpus = try XCTUnwrap(GPUStatsParser.parseGPUs(from: data))
        XCTAssertEqual(gpus.count, 1)
        XCTAssertEqual(gpus[0].deviceId, "Apple M4 Pro")
        XCTAssertEqual(gpus[0].model, "Apple M4 Pro")
        XCTAssertEqual(gpus[0].vendor, "sppci_vendor_Apple")
        XCTAssertEqual(gpus[0].cores, "16")
    }

    func testMatchesPCIGPUByDeviceId() throws {
        let stats = GPUStatsParser.parseStatistics(
            from: [[
                "IOPCIMatch": "0x73401002",
                "PerformanceStatistics": ["Device Utilization %": 42, "Temperature(C)": 61.5],
            ]],
            smcTemperature: nil
        )
        XCTAssertEqual(stats.count, 1)
        let matched = GPUStatsParser.matchStatistic(
            deviceId: "0x7340",
            model: "AMD Radeon Pro 5300M",
            vendor: "AMD",
            in: stats
        )
        XCTAssertEqual(matched?.usagePercentage, 42)
        XCTAssertEqual(matched?.temperature, 61.5)
    }

    func testMatchesAppleSiliconAcceleratorByModel() throws {
        let stats = GPUStatsParser.parseStatistics(
            from: [[
                "IOClass": "AGXAcceleratorG16X",
                "model": "Apple M4 Pro",
                "PerformanceStatistics": ["Device Utilization %": 18],
            ]],
            smcTemperature: nil
        )
        XCTAssertEqual(stats.count, 1)
        let matched = GPUStatsParser.matchStatistic(
            deviceId: "Apple M4 Pro",
            model: "Apple M4 Pro",
            vendor: "sppci_vendor_Apple",
            in: stats
        )
        XCTAssertEqual(matched?.usagePercentage, 18)
        XCTAssertNil(matched?.temperature)
    }

    func testMissingUtilizationIsOmittedInsteadOfZero() {
        let stats = GPUStatsParser.parseStatistics(
            from: [[
                "IOClass": "AGXAcceleratorG16X",
                "model": "Apple M4 Pro",
                "PerformanceStatistics": ["Renderer Utilization %": 5],
            ]],
            smcTemperature: nil
        )
        XCTAssertTrue(stats.isEmpty)
    }

    func testUnmatchedGPUReturnsNil() {
        let stats = [
            GPUStatistic(
                pciMatch: "0x1234",
                model: "Other GPU",
                ioClass: nil,
                usagePercentage: 10,
                temperature: nil,
                coreClock: nil,
                memoryClock: nil
            ),
        ]
        XCTAssertNil(
            GPUStatsParser.matchStatistic(
                deviceId: "0x9999",
                model: "Unknown",
                vendor: "Unknown",
                in: stats
            )
        )
    }

    func testAppleSiliconFallbackWhenModelDiffers() {
        let stats = GPUStatsParser.parseStatistics(
            from: [[
                "IOClass": "AGXAcceleratorG16X",
                "PerformanceStatistics": ["GPU Activity(%)": 27],
            ]],
            smcTemperature: nil
        )
        let matched = GPUStatsParser.matchStatistic(
            deviceId: "Apple M4 Pro",
            model: "Apple M4 Pro",
            vendor: "sppci_vendor_Apple",
            in: stats
        )
        XCTAssertEqual(matched?.usagePercentage, 27)
    }
}
