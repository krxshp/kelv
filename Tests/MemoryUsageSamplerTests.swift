import Darwin
import XCTest

final class MemoryUsageSamplerTests: XCTestCase {
    private let pageSize: UInt64 = 16384
    private let pagesPerGiB: UInt32 = 65536

    func testActivityMonitorCategoriesAndPhysicalTotal() throws {
        var stats = vm_statistics64()
        stats.free_count = pagesPerGiB * 2
        stats.active_count = pagesPerGiB * 4
        stats.inactive_count = pagesPerGiB * 3
        stats.speculative_count = pagesPerGiB * 1
        stats.wire_count = pagesPerGiB * 2
        stats.compressor_page_count = pagesPerGiB * 3
        stats.internal_page_count = pagesPerGiB * 5
        stats.purgeable_count = pagesPerGiB * 1
        stats.external_page_count = pagesPerGiB * 2

        let physicalBytes = UInt64(16) * 1024 * 1024 * 1024
        let snapshot = MemoryUsageSampler.snapshot(
            vmStats: stats,
            pageSize: pageSize,
            physicalMemoryBytes: physicalBytes,
            pressureLevel: .normal
        )

        XCTAssertEqual(snapshot.appMemory, 4, accuracy: 0.0001)
        XCTAssertEqual(snapshot.cachedFiles, 3, accuracy: 0.0001)
        XCTAssertEqual(snapshot.wired, 2, accuracy: 0.0001)
        XCTAssertEqual(snapshot.compressed, 3, accuracy: 0.0001)
        XCTAssertEqual(snapshot.used, 9, accuracy: 0.0001)
        XCTAssertEqual(snapshot.total, 16, accuracy: 0.0001)
        XCTAssertEqual(snapshot.available, 7, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(snapshot.usedPercentage), 56.25, accuracy: 0.0001)
        XCTAssertEqual(snapshot.pressureLevel, .normal)
    }

    func testPurgeableGreaterThanInternalDoesNotUnderflow() {
        var stats = vm_statistics64()
        stats.internal_page_count = 10
        stats.purgeable_count = 25
        let snapshot = MemoryUsageSampler.snapshot(
            vmStats: stats,
            pageSize: pageSize,
            physicalMemoryBytes: 0,
            pressureLevel: .unknown
        )
        XCTAssertEqual(snapshot.appMemory, 0)
        XCTAssertNil(snapshot.usedPercentage)
    }

    func testUsedGreaterThanTotalClampsAvailableToZero() throws {
        var stats = vm_statistics64()
        stats.internal_page_count = pagesPerGiB * 10
        stats.wire_count = pagesPerGiB * 4
        let snapshot = MemoryUsageSampler.snapshot(
            vmStats: stats,
            pageSize: pageSize,
            physicalMemoryBytes: UInt64(8) * 1024 * 1024 * 1024,
            pressureLevel: .critical
        )
        XCTAssertEqual(snapshot.available, 0)
        XCTAssertEqual(try XCTUnwrap(snapshot.usedPercentage), 100)
        XCTAssertEqual(try XCTUnwrap(snapshot.availablePercentage), 0)
    }

    func testPressureLevelMapping() {
        XCTAssertEqual(MemoryPressureLevel(rawLevel: 1), .normal)
        XCTAssertEqual(MemoryPressureLevel(rawLevel: 2), .warning)
        XCTAssertEqual(MemoryPressureLevel(rawLevel: 4), .critical)
        XCTAssertEqual(MemoryPressureLevel(rawLevel: 99), .unknown)
    }

    func testDoubleZeroOrAboveAndMemoryString() {
        XCTAssertEqual(Double.infinity.zeroOrAbove, 0)
        XCTAssertEqual((-Double.infinity).zeroOrAbove, 0)
        XCTAssertEqual(Double.nan.zeroOrAbove, 0)
        XCTAssertEqual((-5.0).zeroOrAbove, 0)
        XCTAssertEqual(42.5.zeroOrAbove, 42.5)

        XCTAssertEqual(Double.infinity.memoryString, "N/A")
        XCTAssertEqual(Double.nan.memoryString, "N/A")
        XCTAssertEqual((-1.0).memoryString, "0 MB")
        XCTAssertEqual(0.5.memoryString, "512 MB")
        XCTAssertEqual(12.345.memoryString, "12.35 GB")
    }

    func testLiveMemorySampleMatchesPhysicalMemory() throws {
        let snapshot = try XCTUnwrap(MemoryUsageSampler.sample())
        let expectedTotal = Double(ProcessInfo.processInfo.physicalMemory) / Double(1024 * 1024 * 1024)
        XCTAssertEqual(snapshot.total, expectedTotal, accuracy: 0.001)
        XCTAssertGreaterThan(snapshot.used, 0)
        XCTAssertLessThanOrEqual(snapshot.used, snapshot.total)
        let pct = try XCTUnwrap(snapshot.usedPercentage)
        XCTAssertGreaterThan(pct, 0)
        XCTAssertLessThanOrEqual(pct, 100)
    }
}
