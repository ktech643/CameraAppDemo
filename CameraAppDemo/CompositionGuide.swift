//
//  CompositionGuide.swift
//  ComposeIQ
//
//  Defines composition guide types and their drawing logic
//

import UIKit
import CoreGraphics

// MARK: - Composition Guide Types

enum CompositionGuideType: String, CaseIterable {
    case ruleOfThirds = "Rule of Thirds"
    case centerCross = "Center Cross"
    case goldenRatio = "Golden Ratio"
    case diagonals = "Diagonals"
    
    var iconName: String {
        switch self {
        case .ruleOfThirds: return "grid"
        case .centerCross: return "plus"
        case .goldenRatio: return "fibonacci"
        case .diagonals: return "diagonal.arrow"
        }
    }
}

// MARK: - Composition Guide Renderer

class CompositionGuideRenderer {
    
    static func drawGuide(_ guide: CompositionGuideType, in rect: CGRect, context: CGContext) {
        context.saveGState()
        
        // Set line properties
        context.setStrokeColor(UIColor.white.cgColor)
        context.setLineWidth(1.0)
        context.setAlpha(0.7)
        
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
        
        context.restoreGState()
    }
    
    private static func drawRuleOfThirds(in rect: CGRect, context: CGContext) {
        let width = rect.width
        let height = rect.height
        
        // Vertical lines
        context.move(to: CGPoint(x: width / 3, y: 0))
        context.addLine(to: CGPoint(x: width / 3, y: height))
        
        context.move(to: CGPoint(x: 2 * width / 3, y: 0))
        context.addLine(to: CGPoint(x: 2 * width / 3, y: height))
        
        // Horizontal lines
        context.move(to: CGPoint(x: 0, y: height / 3))
        context.addLine(to: CGPoint(x: width, y: height / 3))
        
        context.move(to: CGPoint(x: 0, y: 2 * height / 3))
        context.addLine(to: CGPoint(x: width, y: 2 * height / 3))
        
        context.strokePath()
    }
    
    private static func drawCenterCross(in rect: CGRect, context: CGContext) {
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
    
    private static func drawGoldenRatio(in rect: CGRect, context: CGContext) {
        let goldenRatio: CGFloat = 1.618
        let width = rect.width
        let height = rect.height
        
        // Golden ratio vertical lines
        let leftDivider = width / goldenRatio
        let rightDivider = width - leftDivider
        
        context.move(to: CGPoint(x: leftDivider, y: 0))
        context.addLine(to: CGPoint(x: leftDivider, y: height))
        
        context.move(to: CGPoint(x: rightDivider, y: 0))
        context.addLine(to: CGPoint(x: rightDivider, y: height))
        
        // Golden ratio horizontal lines
        let topDivider = height / goldenRatio
        let bottomDivider = height - topDivider
        
        context.move(to: CGPoint(x: 0, y: topDivider))
        context.addLine(to: CGPoint(x: width, y: topDivider))
        
        context.move(to: CGPoint(x: 0, y: bottomDivider))
        context.addLine(to: CGPoint(x: width, y: bottomDivider))
        
        context.strokePath()
    }
    
    private static func drawDiagonals(in rect: CGRect, context: CGContext) {
        let width = rect.width
        let height = rect.height
        
        // Main diagonals
        context.move(to: CGPoint(x: 0, y: 0))
        context.addLine(to: CGPoint(x: width, y: height))
        
        context.move(to: CGPoint(x: width, y: 0))
        context.addLine(to: CGPoint(x: 0, y: height))
        
        context.strokePath()
    }
}