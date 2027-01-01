import Foundation

enum GraphColorPreset: String, CaseIterable, Codable, Equatable {
    case monochrome
    case red
    case blue
    case orange
    case yellow

    var hex: String? {
        switch self {
        case .monochrome: return nil
        case .red: return "e03a3e"
        case .blue: return "009ddc"
        case .orange: return "f6821f"
        case .yellow: return "fcb827"
        }
    }

    var label: String {
        switch self {
        case .monochrome: return "Monochrome"
        case .red: return "Red"
        case .blue: return "Blue"
        case .orange: return "Orange"
        case .yellow: return "Yellow"
        }
    }

    static func resolve(rawValue: String?) -> GraphColorPreset {
        guard let rawValue = rawValue, let preset = GraphColorPreset(rawValue: rawValue) else {
            return .monochrome
        }
        return preset
    }
}
