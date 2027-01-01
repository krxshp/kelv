import XCTest

final class NetworkSamplerTests: XCTestCase {
    func testSpeedCalculatorHandlesBaselineDeltaWrapAndInterfaceSwitch() {
        var calc = NetworkSpeedCalculator()

        let first = calc.sample(device: "en0", inBytes: 1000, outBytes: 500, timestamp: 10)
        XCTAssertEqual(first.inBytesPerSecond, 0)
        XCTAssertEqual(first.outBytesPerSecond, 0)

        let second = calc.sample(device: "en0", inBytes: 3000, outBytes: 1500, timestamp: 12)
        XCTAssertEqual(second.inBytesPerSecond, 1000, accuracy: 0.001)
        XCTAssertEqual(second.outBytesPerSecond, 500, accuracy: 0.001)

        // Zero or backwards elapsed time yields zero instead of Inf/negative.
        let sameTime = calc.sample(device: "en0", inBytes: 4000, outBytes: 2000, timestamp: 12)
        XCTAssertEqual(sameTime.inBytesPerSecond, 0)
        XCTAssertEqual(sameTime.outBytesPerSecond, 0)

        // Counter reset returns zero and re-baselines.
        let reset = calc.sample(device: "en0", inBytes: 200, outBytes: 100, timestamp: 14)
        XCTAssertEqual(reset.inBytesPerSecond, 0)
        XCTAssertEqual(reset.outBytesPerSecond, 0)

        // Switching interface resets baseline cleanly.
        let switched = calc.sample(device: "en1", inBytes: 9000, outBytes: 9000, timestamp: 16)
        XCTAssertEqual(switched.inBytesPerSecond, 0)
        XCTAssertEqual(switched.outBytesPerSecond, 0)

        let afterSwitch = calc.sample(device: "en1", inBytes: 9400, outBytes: 9200, timestamp: 18)
        XCTAssertEqual(afterSwitch.inBytesPerSecond, 200, accuracy: 0.001)
        XCTAssertEqual(afterSwitch.outBytesPerSecond, 100, accuracy: 0.001)
    }

    func testNetworkTopParserHandlesEmptyAndMalformedCSV() {
        var parser = NetworkTopParser()
        XCTAssertEqual(parser.parse(csv: "", timestamp: 1), [])
        XCTAssertEqual(parser.parse(csv: ",bytes_in,bytes_out,\n", timestamp: 2), [])
        XCTAssertEqual(parser.parse(csv: "foo,bar\n1,2\n", timestamp: 3), [])
    }

    func testNetworkTopParserPreservesDottedNamesAndPrunesExitedPids() {
        var parser = NetworkTopParser()
        let sample1 = """
        ,bytes_in,bytes_out,
        com.apple.WebKit.1234,1000,200,
        shortlived.5678,500,500,
        """
        XCTAssertEqual(parser.parse(csv: sample1, timestamp: 10), [])

        let sample2 = """
        ,bytes_in,bytes_out,
        com.apple.WebKit.1234,5000,1200,
        """
        let entries = parser.parse(csv: sample2, timestamp: 12)
        XCTAssertEqual(entries.count, 1)
        XCTAssertEqual(entries[0].pid, 1234)
        XCTAssertEqual(entries[0].processName, "com.apple.WebKit")
        XCTAssertEqual(entries[0].inBytesPerSecond, 2000, accuracy: 0.001)
        XCTAssertEqual(entries[0].outBytesPerSecond, 500, accuracy: 0.001)

        // Exited PID 5678 was pruned, so reappearing starts from baseline again.
        let sample3 = """
        ,bytes_in,bytes_out,
        shortlived.5678,99999,99999,
        """
        XCTAssertEqual(parser.parse(csv: sample3, timestamp: 14), [])
    }

    func testNetworkTopParserGuardsZeroElapsedTime() {
        var parser = NetworkTopParser()
        let csv1 = ",bytes_in,bytes_out,\napp.1,0,0,\n"
        let csv2 = ",bytes_in,bytes_out,\napp.1,5000,5000,\n"
        XCTAssertEqual(parser.parse(csv: csv1, timestamp: 10), [])
        XCTAssertEqual(parser.parse(csv: csv2, timestamp: 10), [])
    }

    func testLiveReadInterfaceCountersReturnsMultipleInterfacesWithoutCrash() {
        let counters = NetworkSampler.readInterfaceCounters()
        XCTAssertGreaterThan(counters.count, 1)
        let loopback = counters["lo0"]
        XCTAssertNotNil(loopback)
        XCTAssertEqual(loopback?.isLoopback, true)
    }
}
