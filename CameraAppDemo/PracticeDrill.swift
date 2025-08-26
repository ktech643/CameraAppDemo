//
//  PracticeDrill.swift
//  ComposeIQ
//
//  Defines practice drills for composition training
//

import UIKit

// MARK: - Practice Drill Types

enum PracticeDrillType: String, CaseIterable {
    case ruleOfThirdsSubject = "rule_of_thirds_subject"
    case leadingLines = "leading_lines"
    case symmetry = "symmetry"
    case framingElements = "framing_elements"
    case foregroundBackground = "foreground_background"
    case patterns = "patterns"
    case negativespace = "negative_space"
    case colorHarmony = "color_harmony"
    
    var title: String {
        switch self {
        case .ruleOfThirdsSubject: return "Rule of Thirds Placement"
        case .leadingLines: return "Find Leading Lines"
        case .symmetry: return "Create Symmetry"
        case .framingElements: return "Natural Framing"
        case .foregroundBackground: return "Foreground & Background"
        case .patterns: return "Pattern Recognition"
        case .negativespace: return "Negative Space"
        case .colorHarmony: return "Color Harmony"
        }
    }
    
    var instruction: String {
        switch self {
        case .ruleOfThirdsSubject:
            return "Place your main subject along one of the rule of thirds lines or at an intersection point."
        case .leadingLines:
            return "Look for lines in your scene that lead the viewer's eye toward your subject."
        case .symmetry:
            return "Find or create symmetrical compositions using reflections, architecture, or natural elements."
        case .framingElements:
            return "Use natural elements like branches, windows, or doorways to frame your subject."
        case .foregroundBackground:
            return "Create depth by including interesting elements in both foreground and background."
        case .patterns:
            return "Look for repeating patterns, textures, or shapes that create visual rhythm."
        case .negativespace:
            return "Use empty space around your subject to create a clean, minimalist composition."
        case .colorHarmony:
            return "Look for complementary colors or create monochromatic compositions."
        }
    }
    
    var suggestedGuides: [CompositionGuideType] {
        switch self {
        case .ruleOfThirdsSubject:
            return [.ruleOfThirds]
        case .leadingLines:
            return [.diagonals]
        case .symmetry:
            return [.centerCross]
        case .framingElements:
            return [.ruleOfThirds]
        case .foregroundBackground:
            return [.ruleOfThirds, .diagonals]
        case .patterns:
            return []
        case .negativespace:
            return [.ruleOfThirds]
        case .colorHarmony:
            return []
        }
    }
    
    var difficulty: DrillDifficulty {
        switch self {
        case .ruleOfThirdsSubject, .leadingLines, .symmetry:
            return .beginner
        case .framingElements, .foregroundBackground, .patterns:
            return .intermediate
        case .negativespace, .colorHarmony:
            return .advanced
        }
    }
}

// MARK: - Drill Difficulty

enum DrillDifficulty: String, CaseIterable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    
    var color: UIColor {
        switch self {
        case .beginner: return .systemGreen
        case .intermediate: return .systemOrange
        case .advanced: return .systemRed
        }
    }
}

// MARK: - Practice Drill Model

struct PracticeDrill {
    let type: PracticeDrillType
    let isActive: Bool
    
    var title: String { type.title }
    var instruction: String { type.instruction }
    var suggestedGuides: [CompositionGuideType] { type.suggestedGuides }
    var difficulty: DrillDifficulty { type.difficulty }
    
    init(type: PracticeDrillType, isActive: Bool = false) {
        self.type = type
        self.isActive = isActive
    }
}

// MARK: - Drill Manager

class DrillManager {
    static let shared = DrillManager()
    
    private var availableDrills: [PracticeDrill]
    private var currentDrill: PracticeDrill?
    
    private init() {
        self.availableDrills = PracticeDrillType.allCases.map { PracticeDrill(type: $0) }
    }
    
    func getAllDrills() -> [PracticeDrill] {
        return availableDrills
    }
    
    func getDrillsByDifficulty(_ difficulty: DrillDifficulty) -> [PracticeDrill] {
        return availableDrills.filter { $0.difficulty == difficulty }
    }
    
    func activateDrill(_ drill: PracticeDrill) {
        // Deactivate current drill
        if let currentIndex = availableDrills.firstIndex(where: { $0.isActive }) {
            availableDrills[currentIndex] = PracticeDrill(type: availableDrills[currentIndex].type, isActive: false)
        }
        
        // Activate new drill
        if let newIndex = availableDrills.firstIndex(where: { $0.type == drill.type }) {
            availableDrills[newIndex] = PracticeDrill(type: drill.type, isActive: true)
            currentDrill = availableDrills[newIndex]
        }
    }
    
    func deactivateCurrentDrill() {
        if let currentIndex = availableDrills.firstIndex(where: { $0.isActive }) {
            availableDrills[currentIndex] = PracticeDrill(type: availableDrills[currentIndex].type, isActive: false)
        }
        currentDrill = nil
    }
    
    func getCurrentDrill() -> PracticeDrill? {
        return currentDrill
    }
    
    func getRandomDrill() -> PracticeDrill {
        return availableDrills.randomElement() ?? availableDrills[0]
    }
}