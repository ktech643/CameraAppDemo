//
//  CompositionGuides.swift
//  ComposeIQ
//
//  Composition guide overlays for photography practice
//

import UIKit

enum GuideType: String, CaseIterable {
    case ruleOfThirds = "Rule of Thirds"
    case centerCross = "Center Cross"
    case goldenRatio = "Golden Ratio"
    case diagonals = "Diagonals"
    
    var displayName: String {
        return rawValue
    }
}

class CompositionGuidesView: UIView {
    
    private var activeGuides: Set<GuideType> = []
    private let guideColor = UIColor.white.withAlphaComponent(0.7)
    private let guideLineWidth: CGFloat = 1.0
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        backgroundColor = UIColor.clear
        isUserInteractionEnabled = false
    }
    
    // MARK: - Public Methods
    
    func toggleGuide(_ guide: GuideType) {
        if activeGuides.contains(guide) {
            activeGuides.remove(guide)
        } else {
            activeGuides.insert(guide)
        }
        setNeedsDisplay()
    }
    
    func setGuideActive(_ guide: GuideType, active: Bool) {
        if active {
            activeGuides.insert(guide)
        } else {
            activeGuides.remove(guide)
        }
        setNeedsDisplay()
    }
    
    func isGuideActive(_ guide: GuideType) -> Bool {
        return activeGuides.contains(guide)
    }
    
    func clearAllGuides() {
        activeGuides.removeAll()
        setNeedsDisplay()
    }
    
    // MARK: - Drawing
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        context.setStrokeColor(guideColor.cgColor)
        context.setLineWidth(guideLineWidth)
        
        for guide in activeGuides {
            switch guide {
            case .ruleOfThirds:
                drawRuleOfThirds(in: rect, context: context)
            case .centerCross:
                drawCenterCross(in: rect, context: context)
            case .goldenRatio:
                drawGoldenRatio(in: rect, context: context)
            case .diagonals:
                drawDiagonals(in: rect, context: context)
            }
        }
    }
    
    private func drawRuleOfThirds(in rect: CGRect, context: CGContext) {
        let width = rect.width
        let height = rect.height
        
        // Vertical lines
        let oneThirdX = width / 3
        let twoThirdsX = width * 2 / 3
        
        context.move(to: CGPoint(x: oneThirdX, y: 0))
        context.addLine(to: CGPoint(x: oneThirdX, y: height))
        
        context.move(to: CGPoint(x: twoThirdsX, y: 0))
        context.addLine(to: CGPoint(x: twoThirdsX, y: height))
        
        // Horizontal lines
        let oneThirdY = height / 3
        let twoThirdsY = height * 2 / 3
        
        context.move(to: CGPoint(x: 0, y: oneThirdY))
        context.addLine(to: CGPoint(x: width, y: oneThirdY))
        
        context.move(to: CGPoint(x: 0, y: twoThirdsY))
        context.addLine(to: CGPoint(x: width, y: twoThirdsY))
        
        context.strokePath()
    }
    
    private func drawCenterCross(in rect: CGRect, context: CGContext) {
        let centerX = rect.width / 2
        let centerY = rect.height / 2
        
        // Vertical center line
        context.move(to: CGPoint(x: centerX, y: 0))
        context.addLine(to: CGPoint(x: centerX, y: rect.height))
        
        // Horizontal center line
        context.move(to: CGPoint(x: 0, y: centerY))
        context.addLine(to: CGPoint(x: rect.width, y: centerY))
        
        context.strokePath()
    }
    
    private func drawGoldenRatio(in rect: CGRect, context: CGContext) {
        let width = rect.width
        let height = rect.height
        
        // Golden ratio is approximately 1.618
        let goldenRatio: CGFloat = 1.618
        
        // Vertical golden ratio lines
        let goldenX1 = width / goldenRatio
        let goldenX2 = width - goldenX1
        
        context.move(to: CGPoint(x: goldenX1, y: 0))
        context.addLine(to: CGPoint(x: goldenX1, y: height))
        
        context.move(to: CGPoint(x: goldenX2, y: 0))
        context.addLine(to: CGPoint(x: goldenX2, y: height))
        
        // Horizontal golden ratio lines
        let goldenY1 = height / goldenRatio
        let goldenY2 = height - goldenY1
        
        context.move(to: CGPoint(x: 0, y: goldenY1))
        context.addLine(to: CGPoint(x: width, y: goldenY1))
        
        context.move(to: CGPoint(x: 0, y: goldenY2))
        context.addLine(to: CGPoint(x: width, y: goldenY2))
        
        // Draw golden spiral (simplified)
        drawGoldenSpiral(in: rect, context: context)
        
        context.strokePath()
    }
    
    private func drawGoldenSpiral(in rect: CGRect, context: CGContext) {
        let width = rect.width
        let height = rect.height
        let goldenRatio: CGFloat = 1.618
        
        // Create a simplified golden spiral using arcs
        let minDimension = min(width, height)
        let spiralSize = minDimension * 0.8
        
        let centerX = width / 2
        let centerY = height / 2
        
        // Start from center and draw expanding arcs
        var currentRadius: CGFloat = spiralSize / 10
        let radiusMultiplier = goldenRatio / 4
        
        for i in 0..<4 {
            let angle = CGFloat(i) * .pi / 2
            let startAngle = angle
            let endAngle = angle + .pi / 2
            
            let arcCenterX = centerX + cos(angle + .pi) * currentRadius / 2
            let arcCenterY = centerY + sin(angle + .pi) * currentRadius / 2
            
            context.addArc(center: CGPoint(x: arcCenterX, y: arcCenterY),
                          radius: currentRadius,
                          startAngle: startAngle,
                          endAngle: endAngle,
                          clockwise: false)
            
            currentRadius *= radiusMultiplier
        }
    }
    
    private func drawDiagonals(in rect: CGRect, context: CGContext) {
        // Main diagonal (top-left to bottom-right)
        context.move(to: CGPoint(x: 0, y: 0))
        context.addLine(to: CGPoint(x: rect.width, y: rect.height))
        
        // Anti-diagonal (top-right to bottom-left)
        context.move(to: CGPoint(x: rect.width, y: 0))
        context.addLine(to: CGPoint(x: 0, y: rect.height))
        
        context.strokePath()
    }
}

// MARK: - Aspect Ratio Masking View

class AspectRatioMaskView: UIView {
    
    var aspectRatio: AspectRatio = .ratio3_2 {
        didSet {
            setNeedsDisplay()
        }
    }
    
    private let maskColor = UIColor.black.withAlphaComponent(0.5)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        backgroundColor = UIColor.clear
        isUserInteractionEnabled = false
    }
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        let viewWidth = rect.width
        let viewHeight = rect.height
        let viewAspectRatio = viewWidth / viewHeight
        let targetAspectRatio = aspectRatio.value
        
        var activeRect: CGRect
        
        if viewAspectRatio > targetAspectRatio {
            // View is wider than target - mask left and right
            let activeWidth = viewHeight * targetAspectRatio
            let horizontalOffset = (viewWidth - activeWidth) / 2
            activeRect = CGRect(x: horizontalOffset, y: 0, width: activeWidth, height: viewHeight)
        } else {
            // View is taller than target - mask top and bottom
            let activeHeight = viewWidth / targetAspectRatio
            let verticalOffset = (viewHeight - activeHeight) / 2
            activeRect = CGRect(x: 0, y: verticalOffset, width: viewWidth, height: activeHeight)
        }
        
        // Draw mask outside the active area
        context.setFillColor(maskColor.cgColor)
        
        // Top mask
        if activeRect.minY > 0 {
            let topRect = CGRect(x: 0, y: 0, width: viewWidth, height: activeRect.minY)
            context.fill(topRect)
        }
        
        // Bottom mask
        if activeRect.maxY < viewHeight {
            let bottomRect = CGRect(x: 0, y: activeRect.maxY, width: viewWidth, height: viewHeight - activeRect.maxY)
            context.fill(bottomRect)
        }
        
        // Left mask
        if activeRect.minX > 0 {
            let leftRect = CGRect(x: 0, y: activeRect.minY, width: activeRect.minX, height: activeRect.height)
            context.fill(leftRect)
        }
        
        // Right mask
        if activeRect.maxX < viewWidth {
            let rightRect = CGRect(x: activeRect.maxX, y: activeRect.minY, width: viewWidth - activeRect.maxX, height: activeRect.height)
            context.fill(rightRect)
        }
        
        // Draw border around active area
        context.setStrokeColor(UIColor.white.withAlphaComponent(0.8).cgColor)
        context.setLineWidth(2.0)
        context.stroke(activeRect)
    }
}