import Foundation

enum UpdateFeedConfig {
    static let repository = "krxshp/kelv"
    static let autoUpdateEnabled = false

    static var repoURL: URL? {
        URL(string: "https://github.com/\(repository)")
    }

    static var latestReleaseURL: URL? {
        URL(string: "https://github.com/\(repository)/releases/latest")
    }

    static var latestReleaseAPIURL: URL? {
        URL(string: "https://api.github.com/repos/\(repository)/releases/latest")
    }
}
