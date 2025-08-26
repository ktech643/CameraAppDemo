import Foundation

/// Represents different types of composition guides available in the app
enum CompositionGuide: String, CaseIterable, Identifiable {
    case ruleOfThirds = "Rule of Thirds"
    case centerCross = "Center Cross"
    case goldenRatio = "Golden Ratio"
    case diagonals = "Diagonals"
    
    var id: String { rawValue }
    
    /// Icon name for the guide
    var iconName: String {
        switch self {
        case .ruleOfThirds:
            return "grid"
        case .centerCross:
            return "plus"
        case .goldenRatio:
            return "rectangle.portrait.split.2x1"
        case .diagonals:
            return "diagonal.line"
        }
    }
}