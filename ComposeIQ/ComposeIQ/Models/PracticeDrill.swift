//
//  PracticeDrill.swift
//  ComposeIQ
//
//  Created by ComposeIQ Team
//

import Foundation

struct PracticeDrill {
    let id: String
    let title: String
    let description: String
    let instructions: String
    let suggestedGuide: CompositionGuide
    let difficulty: Difficulty
    let category: Category
    
    enum Difficulty: String, CaseIterable {
        case beginner = "Beginner"
        case intermediate = "Intermediate"
        case advanced = "Advanced"
        
        var color: String {
            switch self {
            case .beginner:
                return "systemGreen"
            case .intermediate:
                return "systemOrange"
            case .advanced:
                return "systemRed"
            }
        }
    }
    
    enum Category: String, CaseIterable {
        case basics = "Basics"
        case lines = "Lines & Shapes"
        case balance = "Balance"
        case depth = "Depth"
        case storytelling = "Storytelling"
    }
}

// Sample drills library
extension PracticeDrill {
    static let drills: [PracticeDrill] = [
        // Beginner drills
        PracticeDrill(
            id: "rule-of-thirds-basics",
            title: "Rule of Thirds Basics",
            description: "Learn to place subjects on intersection points",
            instructions: "Find a subject and position it on one of the four intersection points of the rule of thirds grid. Try different positions to see how it affects the composition.",
            suggestedGuide: .ruleOfThirds,
            difficulty: .beginner,
            category: .basics
        ),
        
        PracticeDrill(
            id: "centered-symmetry",
            title: "Centered Symmetry",
            description: "Practice perfect center compositions",
            instructions: "Find a symmetrical subject and place it perfectly in the center. Use the center cross guide to ensure precise alignment.",
            suggestedGuide: .centerCross,
            difficulty: .beginner,
            category: .basics
        ),
        
        PracticeDrill(
            id: "horizontal-lines",
            title: "Horizontal Lines",
            description: "Use horizons and horizontal elements",
            instructions: "Find a strong horizontal line (horizon, fence, etc.) and place it on either the upper or lower third line. Avoid placing it in the center.",
            suggestedGuide: .ruleOfThirds,
            difficulty: .beginner,
            category: .lines
        ),
        
        // Intermediate drills
        PracticeDrill(
            id: "leading-lines",
            title: "Leading Lines",
            description: "Guide the viewer's eye through the frame",
            instructions: "Find diagonal lines that lead into your frame. Use the diagonal guide to align these lines from corner to corner or along the suggested paths.",
            suggestedGuide: .diagonals,
            difficulty: .intermediate,
            category: .lines
        ),
        
        PracticeDrill(
            id: "golden-ratio-placement",
            title: "Golden Ratio Placement",
            description: "Use the golden ratio for natural balance",
            instructions: "Place your main subject at one of the golden ratio intersection points. Notice how this creates a more dynamic balance than the rule of thirds.",
            suggestedGuide: .goldenRatio,
            difficulty: .intermediate,
            category: .balance
        ),
        
        PracticeDrill(
            id: "foreground-elements",
            title: "Foreground Elements",
            description: "Add depth with foreground objects",
            instructions: "Include an object in the immediate foreground to create depth. Use the rule of thirds to balance the foreground element with your main subject.",
            suggestedGuide: .ruleOfThirds,
            difficulty: .intermediate,
            category: .depth
        ),
        
        PracticeDrill(
            id: "frame-within-frame",
            title: "Frame Within a Frame",
            description: "Use natural frames to focus attention",
            instructions: "Find a natural frame (archway, branches, etc.) and use it to surround your subject. Align the frame edges with the grid guides.",
            suggestedGuide: .ruleOfThirds,
            difficulty: .intermediate,
            category: .depth
        ),
        
        // Advanced drills
        PracticeDrill(
            id: "golden-spiral-flow",
            title: "Golden Spiral Flow",
            description: "Create natural visual flow with the golden spiral",
            instructions: "Compose your image so that key elements follow the golden spiral path. The viewer's eye should naturally flow along the spiral to your main subject.",
            suggestedGuide: .goldenRatio,
            difficulty: .advanced,
            category: .balance
        ),
        
        PracticeDrill(
            id: "negative-space",
            title: "Negative Space",
            description: "Use empty space for impact",
            instructions: "Place your subject in one third of the frame, leaving two-thirds as negative space. This creates breathing room and emphasizes your subject.",
            suggestedGuide: .ruleOfThirds,
            difficulty: .advanced,
            category: .balance
        ),
        
        PracticeDrill(
            id: "layered-composition",
            title: "Layered Composition",
            description: "Create depth with multiple layers",
            instructions: "Compose with distinct foreground, middle ground, and background elements. Use the grid to ensure each layer is properly balanced.",
            suggestedGuide: .ruleOfThirds,
            difficulty: .advanced,
            category: .depth
        ),
        
        PracticeDrill(
            id: "dynamic-diagonals",
            title: "Dynamic Diagonals",
            description: "Create energy with diagonal compositions",
            instructions: "Arrange multiple elements along diagonal lines to create dynamic tension. Use both primary and secondary diagonals for complex compositions.",
            suggestedGuide: .diagonals,
            difficulty: .advanced,
            category: .lines
        ),
        
        PracticeDrill(
            id: "storytelling-moment",
            title: "Storytelling Moment",
            description: "Capture a story in a single frame",
            instructions: "Find a scene that tells a story. Use composition guides to direct attention to the key narrative elements in order of importance.",
            suggestedGuide: .goldenRatio,
            difficulty: .advanced,
            category: .storytelling
        )
    ]
    
    static func drillsForCategory(_ category: Category) -> [PracticeDrill] {
        return drills.filter { $0.category == category }
    }
    
    static func drillsForDifficulty(_ difficulty: Difficulty) -> [PracticeDrill] {
        return drills.filter { $0.difficulty == difficulty }
    }
}