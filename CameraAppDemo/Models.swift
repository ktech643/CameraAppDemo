//
//  Models.swift
//  ComposeIQ
//
//  Created by Jahan on 8/26/25.
//

import Foundation
import UIKit

// MARK: - AspectRatio

enum AspectRatio: Int, CaseIterable {
    case threeByTwo = 0
    case fourByFive = 1
    case oneByOne = 2
    case sixteenByNine = 3
    
    var displayName: String {
        switch self {
        case .threeByTwo: return "3:2"
        case .fourByFive: return "4:5"
        case .oneByOne: return "1:1"
        case .sixteenByNine: return "16:9"
        }
    }
    
    var ratio: CGFloat {
        switch self {
        case .threeByTwo: return 3.0 / 2.0
        case .fourByFive: return 4.0 / 5.0
        case .oneByOne: return 1.0
        case .sixteenByNine: return 16.0 / 9.0
        }
    }
    
    var isLandscape: Bool {
        return ratio > 1.0
    }
}

// MARK: - FocalLength

enum FocalLength: Int, CaseIterable {
    case mm24 = 0
    case mm35 = 1
    case mm50 = 2
    case mm85 = 3
    
    var displayName: String {
        switch self {
        case .mm24: return "24mm"
        case .mm35: return "35mm"
        case .mm50: return "50mm"
        case .mm85: return "85mm"
        }
    }
    
    var cropFactor: CGFloat {
        // Simulates field of view by cropping the camera feed
        // These values are relative to simulate the field of view feeling
        switch self {
        case .mm24: return 1.0  // Wide angle (no crop)
        case .mm35: return 1.3  // Moderate wide
        case .mm50: return 1.6  // Normal
        case .mm85: return 2.2  // Portrait telephoto
        }
    }
    
    var fieldOfViewDescription: String {
        switch self {
        case .mm24: return "Ultra-wide perspective"
        case .mm35: return "Wide-angle view"
        case .mm50: return "Natural perspective"
        case .mm85: return "Portrait telephoto"
        }
    }
}

// MARK: - CompositionGuide

enum CompositionGuide: Int, CaseIterable {
    case ruleOfThirds = 0
    case centerCross = 1
    case goldenRatio = 2
    case diagonals = 3
    
    var displayName: String {
        switch self {
        case .ruleOfThirds: return "Rule of Thirds"
        case .centerCross: return "Center Cross"
        case .goldenRatio: return "Golden Ratio"
        case .diagonals: return "Diagonals"
        }
    }
    
    var shortName: String {
        switch self {
        case .ruleOfThirds: return "R3"
        case .centerCross: return "CX"
        case .goldenRatio: return "GR"
        case .diagonals: return "DG"
        }
    }
    
    var description: String {
        switch self {
        case .ruleOfThirds: return "Divide the frame into thirds horizontally and vertically. Place subjects along lines or intersections."
        case .centerCross: return "Use center lines to align subjects and create balance in your composition."
        case .goldenRatio: return "A spiral guide based on the golden ratio for naturally pleasing compositions."
        case .diagonals: return "Leading diagonal lines to create depth and guide the viewer's eye."
        }
    }
}

// MARK: - PracticeDrill

struct PracticeDrill {
    let id: String
    let title: String
    let instruction: String
    let description: String
    let suggestedGuides: [CompositionGuide]
    let difficulty: DrillDifficulty
    let category: DrillCategory
    
    enum DrillDifficulty: String, CaseIterable {
        case beginner = "Beginner"
        case intermediate = "Intermediate"
        case advanced = "Advanced"
    }
    
    enum DrillCategory: String, CaseIterable {
        case basics = "Basics"
        case lines = "Lines & Shapes"
        case balance = "Balance"
        case depth = "Depth"
        case framing = "Framing"
    }
}

// MARK: - PracticeDrill Library

extension PracticeDrill {
    static let library: [PracticeDrill] = [
        // Basics
        PracticeDrill(
            id: "rule_of_thirds_basic",
            title: "Rule of Thirds - Subject Placement",
            instruction: "Place your main subject on one of the rule of thirds lines",
            description: "Practice placing subjects along the vertical or horizontal third lines rather than centering them.",
            suggestedGuides: [.ruleOfThirds],
            difficulty: .beginner,
            category: .basics
        ),
        
        PracticeDrill(
            id: "center_composition",
            title: "Center Composition",
            instruction: "Center your subject using the center cross guide",
            description: "Sometimes centering works best - practice identifying when central composition is most effective.",
            suggestedGuides: [.centerCross],
            difficulty: .beginner,
            category: .basics
        ),
        
        PracticeDrill(
            id: "horizon_placement",
            title: "Horizon Line Placement",
            instruction: "Place the horizon on the upper or lower third line",
            description: "Avoid placing horizons in the center. Use rule of thirds to emphasize sky or foreground.",
            suggestedGuides: [.ruleOfThirds],
            difficulty: .beginner,
            category: .basics
        ),
        
        // Lines & Shapes
        PracticeDrill(
            id: "leading_lines",
            title: "Find Leading Lines",
            instruction: "Use lines in your scene to guide the eye to your subject",
            description: "Look for roads, fences, architectural elements, or natural lines that draw attention.",
            suggestedGuides: [.diagonals],
            difficulty: .intermediate,
            category: .lines
        ),
        
        PracticeDrill(
            id: "diagonal_composition",
            title: "Diagonal Energy",
            instruction: "Compose using strong diagonal lines for dynamic energy",
            description: "Diagonal lines create movement and energy in static images.",
            suggestedGuides: [.diagonals],
            difficulty: .intermediate,
            category: .lines
        ),
        
        PracticeDrill(
            id: "geometric_shapes",
            title: "Geometric Patterns",
            instruction: "Find and frame interesting geometric shapes or patterns",
            description: "Look for triangles, circles, rectangles in architecture, nature, or shadows.",
            suggestedGuides: [.centerCross, .ruleOfThirds],
            difficulty: .intermediate,
            category: .lines
        ),
        
        // Balance
        PracticeDrill(
            id: "visual_weight",
            title: "Balance Visual Weight",
            instruction: "Balance a heavy subject with smaller elements on the opposite side",
            description: "Create visual balance by positioning subjects of different 'weights' across the frame.",
            suggestedGuides: [.ruleOfThirds],
            difficulty: .intermediate,
            category: .balance
        ),
        
        PracticeDrill(
            id: "symmetry",
            title: "Perfect Symmetry",
            instruction: "Create a perfectly symmetrical composition",
            description: "Use reflections, architecture, or natural elements to create mirror symmetry.",
            suggestedGuides: [.centerCross],
            difficulty: .beginner,
            category: .balance
        ),
        
        // Depth
        PracticeDrill(
            id: "foreground_background",
            title: "Foreground-Background Relationship",
            instruction: "Include interesting foreground elements to create depth",
            description: "Use foreground objects to frame or complement your main subject in the background.",
            suggestedGuides: [.ruleOfThirds, .goldenRatio],
            difficulty: .advanced,
            category: .depth
        ),
        
        PracticeDrill(
            id: "layered_composition",
            title: "Layered Composition",
            instruction: "Create layers: foreground, middle ground, and background",
            description: "Build depth by having clear distinct layers in your composition.",
            suggestedGuides: [.ruleOfThirds],
            difficulty: .advanced,
            category: .depth
        ),
        
        // Framing
        PracticeDrill(
            id: "natural_frame",
            title: "Natural Framing",
            instruction: "Use elements in the scene to frame your subject",
            description: "Look for archways, tree branches, windows, or other elements that can frame your subject.",
            suggestedGuides: [.ruleOfThirds, .centerCross],
            difficulty: .intermediate,
            category: .framing
        ),
        
        PracticeDrill(
            id: "negative_space",
            title: "Negative Space",
            instruction: "Use empty space around your subject effectively",
            description: "Practice using negative space to emphasize your subject and create breathing room.",
            suggestedGuides: [.ruleOfThirds],
            difficulty: .intermediate,
            category: .framing
        ),
        
        // Advanced
        PracticeDrill(
            id: "golden_spiral",
            title: "Golden Spiral Composition",
            instruction: "Compose following the golden ratio spiral",
            description: "Use the golden ratio spiral to create naturally pleasing, dynamic compositions.",
            suggestedGuides: [.goldenRatio],
            difficulty: .advanced,
            category: .balance
        ),
        
        PracticeDrill(
            id: "break_the_rules",
            title: "Break the Rules",
            instruction: "Intentionally break composition rules for creative effect",
            description: "Now that you know the rules, practice breaking them purposefully for artistic impact.",
            suggestedGuides: [],
            difficulty: .advanced,
            category: .basics
        )
    ]
}

// MARK: - DrillSelectionDelegate

protocol DrillSelectionDelegate: AnyObject {
    func didSelectDrill(_ drill: PracticeDrill)
}