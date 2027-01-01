import XCTest

final class TopProcessParserTests: XCTestCase {
    func testParseMemoryMegabytesHandlesUnitsAndDeltaMarkers() throws {
        XCTAssertEqual(try XCTUnwrap(TopProcessParser.parseMemoryMegabytes("23G")), 23 * 1024, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(TopProcessParser.parseMemoryMegabytes("8112K+")), 8112.0 / 1024.0, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(TopProcessParser.parseMemoryMegabytes("1726M+")), 1726.0, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(TopProcessParser.parseMemoryMegabytes("32M-")), 32.0, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(TopProcessParser.parseMemoryMegabytes("512B")), 512.0 / (1024.0 * 1024.0), accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(TopProcessParser.parseMemoryMegabytes("1T")), 1024.0 * 1024.0, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(TopProcessParser.parseMemoryMegabytes("256")), 256.0, accuracy: 0.0001)

        XCTAssertNil(TopProcessParser.parseMemoryMegabytes(""))
        XCTAssertNil(TopProcessParser.parseMemoryMegabytes("N/A"))
        XCTAssertNil(TopProcessParser.parseMemoryMegabytes("10X"))
        XCTAssertNil(TopProcessParser.parseMemoryMegabytes("-5M"))
    }

    func testParseRamRowsPreservesMultiWordCommandsAndExcludesPidZero() {
        let lines = [
            "Processes: 400 total",
            "",
            "PID    COMMAND          MEM",
            "0      kernel_task      32M-",
            "41036  Firefox GPU Help 2G+",
            "49671  top              8112K+",
        ]

        let entries = TopProcessParser.parseRamRows(lines: lines, totalMemoryMB: 16 * 1024)
        XCTAssertEqual(entries.count, 2)
        XCTAssertEqual(entries[0].pid, 41036)
        XCTAssertEqual(entries[0].command, "Firefox GPU Help")
        XCTAssertEqual(entries[0].megabytes, 2048, accuracy: 0.001)
        XCTAssertEqual(entries[0].percentage, 12.5, accuracy: 0.001)
        XCTAssertEqual(entries[1].pid, 49671)
        XCTAssertEqual(entries[1].command, "top")
        XCTAssertEqual(entries[1].megabytes, 8112.0 / 1024.0, accuracy: 0.001)
    }

    func testParseRamRowsGuardsZeroTotalMemory() {
        let lines = [
            "header",
            "",
            "PID COMMAND MEM",
            "100 app 512M",
        ]
        let entries = TopProcessParser.parseRamRows(lines: lines, totalMemoryMB: 0)
        XCTAssertEqual(entries.count, 1)
        XCTAssertEqual(entries[0].percentage, 0)
    }

    func testParseCpuRowsFiltersLowUsageAndPreservesSpaces() {
        let lines = [
            "Processes: 400 total",
            "",
            "PID    %CPU   COMMAND",
            "123    14.5   Window Server",
            "456    0.0    idlehelper",
            "789    0.1    launchd",
        ]
        let entries = TopProcessParser.parseCpuRows(lines: lines)
        XCTAssertEqual(entries.count, 2)
        XCTAssertEqual(entries[0], TopCpuEntry(pid: 123, command: "Window Server", cpu: 14.5))
        XCTAssertEqual(entries[1], TopCpuEntry(pid: 789, command: "launchd", cpu: 0.1))
    }
}
