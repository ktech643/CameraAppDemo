import Foundation
import CoreGraphics

/// Represents different focal lengths to simulate
enum FocalLength: Int, CaseIterable, Identifiable {
    case twentyFour = 24
    case thirtyFive = 35
    case fifty = 50
    case eightyFive = 85
    
    var id: Int { rawValue }
    
    /// Display name for the focal length
    var displayName: String {
        "\(rawValue)mm"
    }
    
    /// Field of view multiplier relative to 50mm
    /// Used to simulate different focal lengths through cropping
    var fieldOfViewMultiplier: CGFloat {
        switch self {
        case .twentyFour:
            return 2.08  // ~84° horizontal FOV
        case .thirtyFive:
            return 1.43  // ~63° horizontal FOV
        case .fifty:
            return 1.0   // ~46° horizontal FOV (baseline)
        case .eightyFive:
            return 0.59  // ~28° horizontal FOV
        }
    }
}