import Foundation

/// Represents a practice drill for composition training
struct PracticeDrill: Identifiable {
    let id = UUID()
    let title: String
    let instruction: String
    let recommendedGuide: CompositionGuide?
    let tips: [String]
    
    /// Predefined drills library
    static let drills: [PracticeDrill] = [
        PracticeDrill(
            title: "Rule of Thirds Portrait",
            instruction: "Place your subject's eye on one of the rule of thirds intersection points.",
            recommendedGuide: .ruleOfThirds,
            tips: [
                "The dominant eye should be on the intersection",
                "Leave space in the direction the subject is looking",
                "Consider the background elements"
            ]
        ),
        PracticeDrill(
            title: "Leading Lines",
            instruction: "Find natural lines in the scene that lead the viewer's eye to your subject.",
            recommendedGuide: .diagonals,
            tips: [
                "Look for roads, fences, or architectural elements",
                "Lines don't have to be straight",
                "Multiple lines can converge on your subject"
            ]
        ),
        PracticeDrill(
            title: "Center Composition",
            instruction: "Place your main subject directly in the center of the frame.",
            recommendedGuide: .centerCross,
            tips: [
                "Works well for symmetrical subjects",
                "Create strong eye contact in portraits",
                "Ensure the background is clean and simple"
            ]
        ),
        PracticeDrill(
            title: "Golden Ratio Spiral",
            instruction: "Position key elements along the golden spiral curve.",
            recommendedGuide: .goldenRatio,
            tips: [
                "Place the main subject at the spiral's center",
                "Use the curve to guide the viewer's eye",
                "Works well with curved natural elements"
            ]
        ),
        PracticeDrill(
            title: "Diagonal Dynamics",
            instruction: "Use diagonal lines to create dynamic tension in your composition.",
            recommendedGuide: .diagonals,
            tips: [
                "Diagonals add energy and movement",
                "Tilt your camera for dramatic effect",
                "Balance multiple diagonals carefully"
            ]
        ),
        PracticeDrill(
            title: "Negative Space",
            instruction: "Use empty space to emphasize your subject and create minimalist compositions.",
            recommendedGuide: .ruleOfThirds,
            tips: [
                "Place subject in lower third for sky emphasis",
                "Use simple backgrounds",
                "Less is often more"
            ]
        ),
        PracticeDrill(
            title: "Frame Within Frame",
            instruction: "Use natural frames like doorways, windows, or branches to frame your subject.",
            recommendedGuide: nil,
            tips: [
                "The frame should complement, not compete",
                "Dark frames create depth",
                "Partial frames can be effective"
            ]
        ),
        PracticeDrill(
            title: "Symmetry Hunter",
            instruction: "Find and capture perfect symmetry in architecture or nature.",
            recommendedGuide: .centerCross,
            tips: [
                "Align carefully with center guides",
                "Watch for distracting elements",
                "Reflections create natural symmetry"
            ]
        )
    ]
}