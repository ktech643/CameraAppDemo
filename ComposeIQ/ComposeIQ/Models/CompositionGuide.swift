//
//  CompositionGuide.swift
//  ComposeIQ
//
//  Created by ComposeIQ Team
//

import Foundation
import UIKit

enum CompositionGuide: String, CaseIterable {
    case ruleOfThirds = "Rule of Thirds"
    case centerCross = "Center Cross"
    case goldenRatio = "Golden Ratio"
    case diagonals = "Diagonals"
    case none = "None"
    
    var icon: String {
        switch self {
        case .ruleOfThirds:
            return "square.grid.3x3"
        case .centerCross:
            return "plus"
        case .goldenRatio:
            return "rectangle.split.3x1"
        case .diagonals:
            return "slash.circle"
        case .none:
            return "eye.slash"
        }
    }
    
    func drawGuide(in rect: CGRect, context: CGContext) {
        context.setStrokeColor(UIColor.white.withAlphaComponent(0.7).cgColor)
        context.setLineWidth(1.0)
        
        switch self {
        case .ruleOfThirds:
            drawRuleOfThirds(in: rect, context: context)
        case .centerCross:
            drawCenterCross(in: rect, context: context)
        case .goldenRatio:
            drawGoldenRatio(in: rect, context: context)
        case .diagonals:
            drawDiagonals(in: rect, context: context)
        case .none:
            break
        }
    }
    
    private func drawRuleOfThirds(in rect: CGRect, context: CGContext) {
        let thirdWidth = rect.width / 3.0
        let thirdHeight = rect.height / 3.0
        
        // Vertical lines
        context.move(to: CGPoint(x: thirdWidth, y: 0))
        context.addLine(to: CGPoint(x: thirdWidth, y: rect.height))
        context.strokePath()
        
        context.move(to: CGPoint(x: thirdWidth * 2, y: 0))
        context.addLine(to: CGPoint(x: thirdWidth * 2, y: rect.height))
        context.strokePath()
        
        // Horizontal lines
        context.move(to: CGPoint(x: 0, y: thirdHeight))
        context.addLine(to: CGPoint(x: rect.width, y: thirdHeight))
        context.strokePath()
        
        context.move(to: CGPoint(x: 0, y: thirdHeight * 2))
        context.addLine(to: CGPoint(x: rect.width, y: thirdHeight * 2))
        context.strokePath()
    }
    
    private func drawCenterCross(in rect: CGRect, context: CGContext) {
        let centerX = rect.width / 2.0
        let centerY = rect.height / 2.0
        let crossSize: CGFloat = 30.0
        
        // Horizontal line
        context.move(to: CGPoint(x: centerX - crossSize, y: centerY))
        context.addLine(to: CGPoint(x: centerX + crossSize, y: centerY))
        context.strokePath()
        
        // Vertical line
        context.move(to: CGPoint(x: centerX, y: centerY - crossSize))
        context.addLine(to: CGPoint(x: centerX, y: centerY + crossSize))
        context.strokePath()
    }
    
    private func drawGoldenRatio(in rect: CGRect, context: CGContext) {
        let phi: CGFloat = 1.618
        
        // Golden ratio vertical lines
        let goldenWidth = rect.width / phi
        context.move(to: CGPoint(x: goldenWidth, y: 0))
        context.addLine(to: CGPoint(x: goldenWidth, y: rect.height))
        context.strokePath()
        
        context.move(to: CGPoint(x: rect.width - goldenWidth, y: 0))
        context.addLine(to: CGPoint(x: rect.width - goldenWidth, y: rect.height))
        context.strokePath()
        
        // Golden ratio horizontal lines
        let goldenHeight = rect.height / phi
        context.move(to: CGPoint(x: 0, y: goldenHeight))
        context.addLine(to: CGPoint(x: rect.width, y: goldenHeight))
        context.strokePath()
        
        context.move(to: CGPoint(x: 0, y: rect.height - goldenHeight))
        context.addLine(to: CGPoint(x: rect.width, y: rect.height - goldenHeight))
        context.strokePath()
        
        // Draw golden spiral (simplified)
        drawGoldenSpiral(in: rect, context: context)
    }
    
    private func drawGoldenSpiral(in rect: CGRect, context: CGContext) {
        let phi: CGFloat = 1.618
        var currentRect = rect
        var rotation: CGFloat = 0
        
        context.setStrokeColor(UIColor.white.withAlphaComponent(0.5).cgColor)
        
        for _ in 0..<6 {
            let center = CGPoint(x: currentRect.midX, y: currentRect.midY)
            let radius = min(currentRect.width, currentRect.height) / 2
            
            context.addArc(center: center, 
                          radius: radius,
                          startAngle: rotation,
                          endAngle: rotation + CGFloat.pi / 2,
                          clockwise: false)
            
            // Calculate next rectangle
            let newWidth = currentRect.width / phi
            let newHeight = currentRect.height / phi
            
            switch Int(rotation / (CGFloat.pi / 2)) % 4 {
            case 0:
                currentRect = CGRect(x: currentRect.minX, 
                                   y: currentRect.minY,
                                   width: newWidth,
                                   height: newHeight)
            case 1:
                currentRect = CGRect(x: currentRect.maxX - newWidth, 
                                   y: currentRect.minY,
                                   width: newWidth,
                                   height: newHeight)
            case 2:
                currentRect = CGRect(x: currentRect.maxX - newWidth, 
                                   y: currentRect.maxY - newHeight,
                                   width: newWidth,
                                   height: newHeight)
            case 3:
                currentRect = CGRect(x: currentRect.minX, 
                                   y: currentRect.maxY - newHeight,
                                   width: newWidth,
                                   height: newHeight)
            default:
                break
            }
            
            rotation += CGFloat.pi / 2
        }
        
        context.strokePath()
    }
    
    private func drawDiagonals(in rect: CGRect, context: CGContext) {
        // Draw main diagonals
        context.move(to: CGPoint(x: 0, y: 0))
        context.addLine(to: CGPoint(x: rect.width, y: rect.height))
        context.strokePath()
        
        context.move(to: CGPoint(x: rect.width, y: 0))
        context.addLine(to: CGPoint(x: 0, y: rect.height))
        context.strokePath()
        
        // Draw secondary diagonals (from midpoints)
        context.setStrokeColor(UIColor.white.withAlphaComponent(0.4).cgColor)
        
        context.move(to: CGPoint(x: rect.width / 2, y: 0))
        context.addLine(to: CGPoint(x: rect.width, y: rect.height / 2))
        context.strokePath()
        
        context.move(to: CGPoint(x: rect.width, y: rect.height / 2))
        context.addLine(to: CGPoint(x: rect.width / 2, y: rect.height))
        context.strokePath()
        
        context.move(to: CGPoint(x: rect.width / 2, y: rect.height))
        context.addLine(to: CGPoint(x: 0, y: rect.height / 2))
        context.strokePath()
        
        context.move(to: CGPoint(x: 0, y: rect.height / 2))
        context.addLine(to: CGPoint(x: rect.width / 2, y: 0))
        context.strokePath()
    }
}