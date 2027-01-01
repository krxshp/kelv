import XCTest

final class DiskUsageTests: XCTestCase {
    func testSplittedByWhitespaceHandlesSpacesTabsAndEmpty() {
        XCTAssertEqual("  en0   1500\t2300  ".splittedByWhitespace, ["en0", "1500", "2300"])
        XCTAssertEqual("".splittedByWhitespace, [])
        XCTAssertEqual("   \t  ".splittedByWhitespace, [])
        XCTAssertEqual("single".splittedByWhitespace, ["single"])
    }

    func testAPFSDefaultDiskSelectsRootWithoutDoubleCounting() {
        let disks = [
            VolumeMetrics(name: "Macintosh HD", path: "/", size: 500, freeSize: 100, isEjectable: false, isRoot: true),
            VolumeMetrics(name: "Data", path: "/Volumes/Data", size: 500, freeSize: 100, isEjectable: false, isRoot: false),
            VolumeMetrics(name: "Installer", path: "/Volumes/Installer", size: 10, freeSize: 1, isEjectable: true, isRoot: false),
        ]

        let selectedDefault = DiskUsageCalculator.defaultDisk(from: disks, selection: "")
        XCTAssertEqual(selectedDefault?.path, "/")
        XCTAssertEqual(selectedDefault?.size, 500)

        let selectedInstaller = DiskUsageCalculator.defaultDisk(from: disks, selection: "Installer")
        XCTAssertEqual(selectedInstaller?.path, "/Volumes/Installer")
        XCTAssertNil(DiskUsageCalculator.defaultDisk(from: disks, selection: "Missing"))
    }

    func testResolveFreeBytesPrioritizesImportantCapacityThenStandardFallback() {
        XCTAssertEqual(
            DiskUsageCalculator.resolveFreeBytes(
                total: 500,
                importantAvailable: 320,
                standardAvailable: 200,
                fallbackFree: 190
            ),
            320
        )
        XCTAssertEqual(
            DiskUsageCalculator.resolveFreeBytes(
                total: 500,
                importantAvailable: 0,
                standardAvailable: 25,
                fallbackFree: 20
            ),
            25
        )
        XCTAssertEqual(
            DiskUsageCalculator.resolveFreeBytes(
                total: 500,
                importantAvailable: 700,
                standardAvailable: nil,
                fallbackFree: nil
            ),
            500
        )
        XCTAssertEqual(
            DiskUsageCalculator.resolveFreeBytes(
                total: 500,
                importantAvailable: nil,
                standardAvailable: nil,
                fallbackFree: 80
            ),
            80
        )
    }

    func testUsedBytesAndUsageRatioGuardUnderflowAndZeroSize() {
        XCTAssertEqual(DiskUsageCalculator.usedBytes(size: 100, freeSize: 150), 0)
        XCTAssertEqual(DiskUsageCalculator.usageRatio(size: 0, freeSize: 0), nil)
        XCTAssertEqual(DiskUsageCalculator.usageRatio(size: 200, freeSize: 50), 0.75)
    }

    func testLiveMountedVolumesIncludesRootAndExcludesRecovery() {
        let volumes = DiskUsageCalculator.readMountedVolumes()
        XCTAssertTrue(volumes.contains(where: { $0.isRoot && $0.path == "/" }))
        XCTAssertFalse(volumes.contains(where: { $0.name == "Recovery" }))
    }
}
