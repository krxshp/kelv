import Foundation

enum LaunchAtLoginAvailability: Equatable {
    case unsupported
    case available(isEnabled: Bool, requiresApproval: Bool)

    var isEnabled: Bool {
        if case let .available(isEnabled, _) = self {
            return isEnabled
        }
        return false
    }

    var requiresApproval: Bool {
        if case let .available(_, requiresApproval) = self {
            return requiresApproval
        }
        return false
    }

    var isSupported: Bool {
        if case .available = self {
            return true
        }
        return false
    }

    enum RawServiceStatus: Equatable {
        case enabled
        case requiresApproval
        case notRegistered
        case notFound
        case unknown
    }

    static func from(osSupported: Bool, status: RawServiceStatus) -> LaunchAtLoginAvailability {
        guard osSupported else {
            return .unsupported
        }

        switch status {
        case .enabled:
            return .available(isEnabled: true, requiresApproval: false)
        case .requiresApproval:
            return .available(isEnabled: true, requiresApproval: true)
        case .notRegistered, .notFound, .unknown:
            return .available(isEnabled: false, requiresApproval: false)
        }
    }
}
