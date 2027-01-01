import XCTest

final class LaunchAtLoginTests: XCTestCase {
    func testUnsupportedMacOS12DisablesToggle() {
        let state = LaunchAtLoginAvailability.from(osSupported: false, status: .enabled)
        XCTAssertEqual(state, .unsupported)
        XCTAssertFalse(state.isSupported)
        XCTAssertFalse(state.isEnabled)
        XCTAssertFalse(state.requiresApproval)
    }

    func testServiceStatusMappingsOnMacOS13AndLater() {
        let enabled = LaunchAtLoginAvailability.from(osSupported: true, status: .enabled)
        XCTAssertEqual(enabled, .available(isEnabled: true, requiresApproval: false))
        XCTAssertTrue(enabled.isSupported)
        XCTAssertTrue(enabled.isEnabled)
        XCTAssertFalse(enabled.requiresApproval)

        let pending = LaunchAtLoginAvailability.from(osSupported: true, status: .requiresApproval)
        XCTAssertEqual(pending, .available(isEnabled: true, requiresApproval: true))
        XCTAssertTrue(pending.isSupported)
        XCTAssertTrue(pending.isEnabled)
        XCTAssertTrue(pending.requiresApproval)

        for status in [LaunchAtLoginAvailability.RawServiceStatus.notRegistered, .notFound, .unknown] {
            let disabled = LaunchAtLoginAvailability.from(osSupported: true, status: status)
            XCTAssertEqual(disabled, .available(isEnabled: false, requiresApproval: false))
            XCTAssertTrue(disabled.isSupported)
            XCTAssertFalse(disabled.isEnabled)
            XCTAssertFalse(disabled.requiresApproval)
        }
    }
}
