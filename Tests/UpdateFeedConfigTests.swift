import XCTest

final class UpdateFeedConfigTests: XCTestCase {
    func testUpdateFeedPointsToKelvAndDisablesAutoUpdate() throws {
        XCTAssertEqual(UpdateFeedConfig.repository, "krxshp/kelv")
        XCTAssertFalse(UpdateFeedConfig.autoUpdateEnabled)

        let repoURL = try XCTUnwrap(UpdateFeedConfig.repoURL)
        let releaseURL = try XCTUnwrap(UpdateFeedConfig.latestReleaseURL)
        let apiURL = try XCTUnwrap(UpdateFeedConfig.latestReleaseAPIURL)

        for url in [repoURL, releaseURL, apiURL] {
            XCTAssertTrue(url.absoluteString.contains("krxshp/kelv"))
            XCTAssertFalse(url.absoluteString.lowercased().contains("gao-sun/eul"))
        }
    }
}
