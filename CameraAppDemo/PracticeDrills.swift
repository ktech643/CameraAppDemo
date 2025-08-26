//
//  PracticeDrills.swift
//  ComposeIQ
//
//  Practice drills library for composition training
//

import UIKit

struct PracticeDrill {
    let id: String
    let title: String
    let instruction: String
    let recommendedGuides: [GuideType]
    let category: DrillCategory
    let difficulty: DrillDifficulty
    
    init(id: String, title: String, instruction: String, recommendedGuides: [GuideType] = [], category: DrillCategory, difficulty: DrillDifficulty = .beginner) {
        self.id = id
        self.title = title
        self.instruction = instruction
        self.recommendedGuides = recommendedGuides
        self.category = category
        self.difficulty = difficulty
    }
}

enum DrillCategory: String, CaseIterable {
    case composition = "Composition"
    case lighting = "Lighting"
    case subjects = "Subjects"
    case perspective = "Perspective"
    
    var displayName: String {
        return rawValue
    }
}

enum DrillDifficulty: String, CaseIterable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    
    var displayName: String {
        return rawValue
    }
}

class PracticeDrillsManager {
    static let shared = PracticeDrillsManager()
    
    private init() {}
    
    lazy var allDrills: [PracticeDrill] = {
        return createDrillsLibrary()
    }()
    
    func getDrills(for category: DrillCategory) -> [PracticeDrill] {
        return allDrills.filter { $0.category == category }
    }
    
    func getDrills(for difficulty: DrillDifficulty) -> [PracticeDrill] {
        return allDrills.filter { $0.difficulty == difficulty }
    }
    
    func getRandomDrill() -> PracticeDrill? {
        return allDrills.randomElement()
    }
    
    func getDrill(by id: String) -> PracticeDrill? {
        return allDrills.first { $0.id == id }
    }
    
    private func createDrillsLibrary() -> [PracticeDrill] {
        return [
            // MARK: - Composition Drills
            PracticeDrill(
                id: "rule_of_thirds_subject",
                title: "Rule of Thirds Subject",
                instruction: "Place your main subject on one of the rule of thirds intersection points. This creates more dynamic and visually interesting compositions.",
                recommendedGuides: [.ruleOfThirds],
                category: .composition,
                difficulty: .beginner
            ),
            
            PracticeDrill(
                id: "rule_of_thirds_horizon",
                title: "Rule of Thirds Horizon",
                instruction: "Position the horizon line along either the upper or lower third line. This gives more prominence to either the sky or foreground.",
                recommendedGuides: [.ruleOfThirds],
                category: .composition,
                difficulty: .beginner
            ),
            
            PracticeDrill(
                id: "center_composition",
                title: "Centered Composition",
                instruction: "Place your subject exactly in the center for a formal, symmetrical composition. Works well for portraits and architectural subjects.",
                recommendedGuides: [.centerCross],
                category: .composition,
                difficulty: .beginner
            ),
            
            PracticeDrill(
                id: "leading_lines",
                title: "Find Leading Lines",
                instruction: "Look for lines in your scene that lead the eye toward your subject. Use roads, fences, shadows, or architectural elements.",
                recommendedGuides: [.diagonals],
                category: .composition,
                difficulty: .intermediate
            ),
            
            PracticeDrill(
                id: "diagonal_composition",
                title: "Diagonal Composition",
                instruction: "Arrange elements along the diagonal lines to create dynamic energy and movement in your composition.",
                recommendedGuides: [.diagonals],
                category: .composition,
                difficulty: .intermediate
            ),
            
            PracticeDrill(
                id: "golden_ratio_placement",
                title: "Golden Ratio Placement",
                instruction: "Use the golden ratio guides to place your subject at the most aesthetically pleasing position. This creates naturally balanced compositions.",
                recommendedGuides: [.goldenRatio],
                category: .composition,
                difficulty: .advanced
            ),
            
            // MARK: - Perspective Drills
            PracticeDrill(
                id: "low_angle_power",
                title: "Low Angle Power",
                instruction: "Get low and shoot upward to make your subject appear more powerful and imposing. Great for portraits and architecture.",
                recommendedGuides: [],
                category: .perspective,
                difficulty: .beginner
            ),
            
            PracticeDrill(
                id: "high_angle_overview",
                title: "High Angle Overview",
                instruction: "Shoot from above to show the relationship between your subject and its surroundings. Creates context and scale.",
                recommendedGuides: [],
                category: .perspective,
                difficulty: .beginner
            ),
            
            PracticeDrill(
                id: "wide_angle_context",
                title: "Wide Angle Context",
                instruction: "Use the 24mm focal length to capture environmental context. Show your subject in relation to their surroundings.",
                recommendedGuides: [.ruleOfThirds],
                category: .perspective,
                difficulty: .intermediate
            ),
            
            PracticeDrill(
                id: "portrait_compression",
                title: "Portrait Compression",
                instruction: "Use the 85mm focal length to compress the background and isolate your subject. Great for portrait photography.",
                recommendedGuides: [.ruleOfThirds, .centerCross],
                category: .perspective,
                difficulty: .intermediate
            ),
            
            // MARK: - Lighting Drills
            PracticeDrill(
                id: "backlight_silhouette",
                title: "Backlight Silhouette",
                instruction: "Position your subject between you and a bright light source to create a dramatic silhouette effect.",
                recommendedGuides: [.ruleOfThirds],
                category: .lighting,
                difficulty: .beginner
            ),
            
            PracticeDrill(
                id: "side_light_drama",
                title: "Side Light Drama",
                instruction: "Use side lighting to create dramatic shadows and highlight the texture and form of your subject.",
                recommendedGuides: [],
                category: .lighting,
                difficulty: .intermediate
            ),
            
            PracticeDrill(
                id: "golden_hour_warmth",
                title: "Golden Hour Warmth",
                instruction: "Practice during golden hour (sunrise/sunset) to capture warm, soft lighting that flatters any subject.",
                recommendedGuides: [.ruleOfThirds, .goldenRatio],
                category: .lighting,
                difficulty: .beginner
            ),
            
            // MARK: - Subject Drills
            PracticeDrill(
                id: "fill_frame",
                title: "Fill the Frame",
                instruction: "Get close to your subject so it fills most of the frame. This creates impact and eliminates distracting elements.",
                recommendedGuides: [.centerCross],
                category: .subjects,
                difficulty: .beginner
            ),
            
            PracticeDrill(
                id: "negative_space",
                title: "Use Negative Space",
                instruction: "Leave plenty of empty space around your subject to create a minimalist, contemplative composition.",
                recommendedGuides: [.ruleOfThirds],
                category: .subjects,
                difficulty: .intermediate
            ),
            
            PracticeDrill(
                id: "layered_composition",
                title: "Layered Composition",
                instruction: "Create depth by including foreground, middle ground, and background elements in your composition.",
                recommendedGuides: [.ruleOfThirds, .diagonals],
                category: .subjects,
                difficulty: .advanced
            ),
            
            PracticeDrill(
                id: "pattern_repetition",
                title: "Pattern and Repetition",
                instruction: "Look for repeating patterns, textures, or shapes. Then find an element that breaks the pattern for visual interest.",
                recommendedGuides: [],
                category: .subjects,
                difficulty: .intermediate
            ),
            
            PracticeDrill(
                id: "symmetry_reflection",
                title: "Symmetry and Reflection",
                instruction: "Find perfect symmetry in architecture, nature, or reflections. Use the center guides to ensure perfect alignment.",
                recommendedGuides: [.centerCross],
                category: .subjects,
                difficulty: .intermediate
            )
        ]
    }
}

// MARK: - Drill Instruction Overlay View

class DrillInstructionView: UIView {
    
    private let containerView = UIView()
    private let titleLabel = UILabel()
    private let instructionLabel = UILabel()
    private let closeButton = UIButton(type: .system)
    private let guideSuggestionLabel = UILabel()
    
    var onClose: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        backgroundColor = UIColor.black.withAlphaComponent(0.7)
        
        // Container view with rounded corners
        containerView.backgroundColor = UIColor.white
        containerView.layer.cornerRadius = 12
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowRadius = 8
        containerView.layer.shadowOpacity = 0.3
        addSubview(containerView)
        
        // Title label
        titleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        titleLabel.textColor = UIColor.black
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 1
        containerView.addSubview(titleLabel)
        
        // Instruction label
        instructionLabel.font = UIFont.systemFont(ofSize: 16)
        instructionLabel.textColor = UIColor.darkGray
        instructionLabel.textAlignment = .left
        instructionLabel.numberOfLines = 0
        containerView.addSubview(instructionLabel)
        
        // Guide suggestion label
        guideSuggestionLabel.font = UIFont.systemFont(ofSize: 14)
        guideSuggestionLabel.textColor = UIColor.systemTeal
        guideSuggestionLabel.textAlignment = .center
        guideSuggestionLabel.numberOfLines = 0
        containerView.addSubview(guideSuggestionLabel)
        
        // Close button
        closeButton.setTitle("Got it!", for: .normal)
        closeButton.setTitleColor(UIColor.white, for: .normal)
        closeButton.backgroundColor = UIColor.systemTeal
        closeButton.layer.cornerRadius = 8
        closeButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        closeButton.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        containerView.addSubview(closeButton)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        containerView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        guideSuggestionLabel.translatesAutoresizingMaskIntoConstraints = false
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // Container view
            containerView.centerXAnchor.constraint(equalTo: centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: centerYAnchor),
            containerView.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 32),
            containerView.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -32),
            containerView.widthAnchor.constraint(lessThanOrEqualToConstant: 400),
            
            // Title
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            // Instruction
            instructionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            instructionLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            instructionLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            // Guide suggestion
            guideSuggestionLabel.topAnchor.constraint(equalTo: instructionLabel.bottomAnchor, constant: 16),
            guideSuggestionLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            guideSuggestionLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            // Close button
            closeButton.topAnchor.constraint(equalTo: guideSuggestionLabel.bottomAnchor, constant: 20),
            closeButton.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            closeButton.widthAnchor.constraint(equalToConstant: 120),
            closeButton.heightAnchor.constraint(equalToConstant: 44),
            closeButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -20)
        ])
    }
    
    func showDrill(_ drill: PracticeDrill) {
        titleLabel.text = drill.title
        instructionLabel.text = drill.instruction
        
        if !drill.recommendedGuides.isEmpty {
            let guideNames = drill.recommendedGuides.map { $0.displayName }.joined(separator: ", ")
            guideSuggestionLabel.text = "💡 Try using: \(guideNames)"
        } else {
            guideSuggestionLabel.text = ""
        }
        
        // Animate in
        alpha = 0
        transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: [], animations: {
            self.alpha = 1
            self.transform = .identity
        })
    }
    
    @objc private func closeButtonTapped() {
        UIView.animate(withDuration: 0.2, animations: {
            self.alpha = 0
            self.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            self.removeFromSuperview()
            self.onClose?()
        }
    }
}