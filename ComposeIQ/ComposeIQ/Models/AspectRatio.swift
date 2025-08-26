import Foundation
import CoreGraphics

/// Represents different aspect ratios available in the app
enum AspectRatio: String, CaseIterable, Identifiable {
    case threeByTwo = "3:2"
    case fourByFive = "4:5"
    case oneByOne = "1:1"
    case sixteenByNine = "16:9"
    
    var id: String { rawValue }
    
    /// The numerical ratio value
    var ratio: CGFloat {
        switch self {
        case .threeByTwo:
            return 3.0 / 2.0
        case .fourByFive:
            return 4.0 / 5.0
        case .oneByOne:
            return 1.0
        case .sixteenByNine:
            return 16.0 / 9.0
        }
    }
    
    /// Icon representation for UI
    var iconName: String {
        switch self {
        case .threeByTwo:
            return "rectangle.ratio.3.to.2"
        case .fourByFive:
            return "rectangle.ratio.4.to.5"
        case .oneByOne:
            return "square"
        case .sixteenByNine:
            return "rectangle.ratio.16.to.9"
        }
    }
}