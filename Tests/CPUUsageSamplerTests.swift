import XCTest

final class CPUUsageSamplerTests: XCTestCase {
    func testUsesOnlyTicksSinceBaseline() throws {
        var sampler = CPUUsageSampler()
        XCTAssertNil(sampler.sample(ticks: (100, 200, 300, 400)))
        let usage = try XCTUnwrap(sampler.sample(ticks: (125, 210, 360, 405)))
        XCTAssertEqual(usage.user, 25, accuracy: 0.0001)
        XCTAssertEqual(usage.system, 10, accuracy: 0.0001)
        XCTAssertEqual(usage.idle, 60, accuracy: 0.0001)
        XCTAssertEqual(usage.nice, 5, accuracy: 0.0001)
    }

    func testUnchangedCountersDoNotCreateASample() throws {
        var sampler = CPUUsageSampler()
        XCTAssertNil(sampler.sample(ticks: (10, 10, 10, 10)))
        XCTAssertNil(sampler.sample(ticks: (10, 10, 10, 10)))
        let usage = try XCTUnwrap(sampler.sample(ticks: (10, 10, 12, 10)))
        XCTAssertEqual(usage.idle, 100)
        XCTAssertEqual(usage.user + usage.system + usage.nice, 0)
    }

    func testUInt32Rollover() throws {
        var sampler = CPUUsageSampler()
        XCTAssertNil(sampler.sample(ticks: (.max - 1, 100, 500, 2)))
        let usage = try XCTUnwrap(sampler.sample(ticks: (1, 101, 506, 2)))
        XCTAssertEqual(usage.user, 30, accuracy: 0.0001)
        XCTAssertEqual(usage.system, 10, accuracy: 0.0001)
        XCTAssertEqual(usage.idle, 60, accuracy: 0.0001)
        XCTAssertEqual(usage.nice, 0)
    }

    func testFailedReadClearsBaseline() throws {
        var sampler = CPUUsageSampler()
        XCTAssertNil(sampler.sample(ticks: (10, 20, 30, 40)))
        XCTAssertNil(sampler.sample(ticks: nil))
        XCTAssertNil(sampler.sample(ticks: (100, 100, 100, 100)))
        let usage = try XCTUnwrap(sampler.sample(ticks: (101, 100, 100, 100)))
        XCTAssertEqual(usage.user, 100)
    }
}
