//
//  CompositionOverlayView.swift
//  ComposeIQ
//
//  Created by Jahan on 8/26/25.
//

import UIKit

class CompositionOverlayView: UIView {
    
    var activeGuides: Set<CompositionGuide> = [] {
        didSet {
            setNeedsDisplay()
        }
    }
    
    var aspectRatio: AspectRatio = .fourByFive {
        didSet {
            setNeedsDisplay()
        }
    }
    
    private let lineWidth: CGFloat = 1.0
    private let lineColor = UIColor.white.withAlphaComponent(0.7)
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        // Calculate the active area based on aspect ratio
        let activeFrame = calculateActiveFrame(in: rect)
        
        // Draw each active guide
        for guide in activeGuides {
            drawGuide(guide, in: activeFrame, context: context)
        }
    }
    
    private func calculateActiveFrame(in rect: CGRect) -> CGRect {
        let targetRatio = aspectRatio.ratio
        let currentRatio = rect.width / rect.height
        
        var activeFrame = rect
        
        if aspectRatio.isLandscape {
            // Landscape aspect ratio
            if currentRatio > targetRatio {
                // Screen is wider than target, letterbox horizontally
                let targetWidth = rect.height * targetRatio
                activeFrame = CGRect(
                    x: (rect.width - targetWidth) / 2,
                    y: 0,
                    width: targetWidth,
                    height: rect.height
                )
            } else {
                // Screen is taller than target, letterbox vertically
                let targetHeight = rect.width / targetRatio
                activeFrame = CGRect(
                    x: 0,
                    y: (rect.height - targetHeight) / 2,
                    width: rect.width,
                    height: targetHeight
                )
            }
        } else {
            // Portrait aspect ratio
            if currentRatio > targetRatio {
                // Screen is wider than target, letterbox horizontally
                let targetWidth = rect.height * targetRatio
                activeFrame = CGRect(
                    x: (rect.width - targetWidth) / 2,
                    y: 0,
                    width: targetWidth,
                    height: rect.height
                )
            } else {
                // Screen is taller than target, letterbox vertically
                let targetHeight = rect.width / targetRatio
                activeFrame = CGRect(
                    x: 0,
                    y: (rect.height - targetHeight) / 2,
                    width: rect.width,
                    height: targetHeight
                )
            }
        }
        
        return activeFrame
    }
    
    private func drawGuide(_ guide: CompositionGuide, in frame: CGRect, context: CGContext) {
        context.setStrokeColor(lineColor.cgColor)
        context.setLineWidth(lineWidth)
        
        switch guide {
        case .ruleOfThirds:
            drawRuleOfThirds(in: frame, context: context)
        case .centerCross:
            drawCenterCross(in: frame, context: context)
        case .goldenRatio:
            drawGoldenRatio(in: frame, context: context)
        case .diagonals:
            drawDiagonals(in: frame, context: context)
        }
    }
    
    private func drawRuleOfThirds(in frame: CGRect, context: CGContext) {
        let thirdWidth = frame.width / 3
        let thirdHeight = frame.height / 3
        
        // Vertical lines
        context.move(to: CGPoint(x: frame.minX + thirdWidth, y: frame.minY))
        context.addLine(to: CGPoint(x: frame.minX + thirdWidth, y: frame.maxY))
        
        context.move(to: CGPoint(x: frame.minX + 2 * thirdWidth, y: frame.minY))
        context.addLine(to: CGPoint(x: frame.minX + 2 * thirdWidth, y: frame.maxY))
        
        // Horizontal lines
        context.move(to: CGPoint(x: frame.minX, y: frame.minY + thirdHeight))
        context.addLine(to: CGPoint(x: frame.maxX, y: frame.minY + thirdHeight))
        
        context.move(to: CGPoint(x: frame.minX, y: frame.minY + 2 * thirdHeight))
        context.addLine(to: CGPoint(x: frame.maxX, y: frame.minY + 2 * thirdHeight))
        
        context.strokePath()
        
        // Draw intersection points
        drawIntersectionPoints(in: frame, context: context)
    }
    
    private func drawIntersectionPoints(in frame: CGRect, context: CGContext) {
        let thirdWidth = frame.width / 3
        let thirdHeight = frame.height / 3
        let pointRadius: CGFloat = 3
        
        let intersections = [
            CGPoint(x: frame.minX + thirdWidth, y: frame.minY + thirdHeight),
            CGPoint(x: frame.minX + 2 * thirdWidth, y: frame.minY + thirdHeight),
            CGPoint(x: frame.minX + thirdWidth, y: frame.minY + 2 * thirdHeight),
            CGPoint(x: frame.minX + 2 * thirdWidth, y: frame.minY + 2 * thirdHeight)
        ]
        
        context.setFillColor(lineColor.cgColor)
        for point in intersections {
            context.fillEllipse(in: CGRect(
                x: point.x - pointRadius,
                y: point.y - pointRadius,
                width: pointRadius * 2,
                height: pointRadius * 2
            ))
        }
    }
    
    private func drawCenterCross(in frame: CGRect, context: CGContext) {
        let centerX = frame.midX
        let centerY = frame.midY
        
        // Vertical center line
        context.move(to: CGPoint(x: centerX, y: frame.minY))
        context.addLine(to: CGPoint(x: centerX, y: frame.maxY))
        
        // Horizontal center line
        context.move(to: CGPoint(x: frame.minX, y: centerY))
        context.addLine(to: CGPoint(x: frame.maxX, y: centerY))
        
        context.strokePath()
        
        // Draw center point
        let pointRadius: CGFloat = 4
        context.setFillColor(lineColor.cgColor)
        context.fillEllipse(in: CGRect(
            x: centerX - pointRadius,
            y: centerY - pointRadius,
            width: pointRadius * 2,
            height: pointRadius * 2
        ))
    }
    
    private func drawGoldenRatio(in frame: CGRect, context: CGContext) {
        // Golden ratio spiral
        drawGoldenSpiral(in: frame, context: context)
        
        // Golden ratio grid lines
        drawGoldenRatioGrid(in: frame, context: context)
    }
    
    private func drawGoldenSpiral(in frame: CGRect, context: CGContext) {
        let phi: CGFloat = 1.618033988749895 // Golden ratio
        
        // Calculate spiral parameters based on frame
        let width = frame.width
        let height = frame.height
        
        // Start with the largest rectangle
        var rects: [CGRect] = []
        
        // Create golden ratio rectangles
        if width > height {
            // Landscape orientation
            let goldenWidth = height * phi
            if goldenWidth <= width {
                let startRect = CGRect(
                    x: frame.minX,
                    y: frame.minY,
                    width: goldenWidth,
                    height: height
                )
                rects = createGoldenRectangles(from: startRect, iterations: 4)
            }
        } else {
            // Portrait orientation
            let goldenHeight = width * phi
            if goldenHeight <= height {
                let startRect = CGRect(
                    x: frame.minX,
                    y: frame.minY,
                    width: width,
                    height: goldenHeight
                )
                rects = createGoldenRectangles(from: startRect, iterations: 4)
            }
        }
        
        // Draw the spiral through the rectangles
        if !rects.isEmpty {
            drawSpiralThroughRectangles(rects, context: context)
        }
    }
    
    private func createGoldenRectangles(from rect: CGRect, iterations: Int) -> [CGRect] {
        var rects: [CGRect] = [rect]
        var currentRect = rect
        
        for i in 0..<iterations {
            let phi: CGFloat = 1.618033988749895
            let isEven = i % 2 == 0
            
            if currentRect.width > currentRect.height {
                // Split vertically
                let newWidth = currentRect.height
                let newHeight = currentRect.height
                
                if isEven {
                    currentRect = CGRect(
                        x: currentRect.maxX - newWidth,
                        y: currentRect.minY,
                        width: newWidth,
                        height: newHeight
                    )
                } else {
                    currentRect = CGRect(
                        x: currentRect.minX,
                        y: currentRect.maxY - newHeight,
                        width: newWidth,
                        height: newHeight
                    )
                }
            } else {
                // Split horizontally
                let newWidth = currentRect.width
                let newHeight = currentRect.width
                
                if isEven {
                    currentRect = CGRect(
                        x: currentRect.minX,
                        y: currentRect.maxY - newHeight,
                        width: newWidth,
                        height: newHeight
                    )
                } else {
                    currentRect = CGRect(
                        x: currentRect.maxX - newWidth,
                        y: currentRect.minY,
                        width: newWidth,
                        height: newHeight
                    )
                }
            }
            
            rects.append(currentRect)
        }
        
        return rects
    }
    
    private func drawSpiralThroughRectangles(_ rects: [CGRect], context: CGContext) {
        guard rects.count >= 2 else { return }
        
        // Draw quarter circles in each rectangle to form spiral
        for (index, rect) in rects.enumerated() {
            if index == rects.count - 1 { break }
            
            let center: CGPoint
            let startAngle: CGFloat
            let endAngle: CGFloat
            let radius = min(rect.width, rect.height) / 2
            
            switch index % 4 {
            case 0: // Top-right quarter
                center = CGPoint(x: rect.minX, y: rect.maxY)
                startAngle = -CGFloat.pi / 2
                endAngle = 0
            case 1: // Top-left quarter
                center = CGPoint(x: rect.maxX, y: rect.maxY)
                startAngle = CGFloat.pi
                endAngle = -CGFloat.pi / 2
            case 2: // Bottom-left quarter
                center = CGPoint(x: rect.maxX, y: rect.minY)
                startAngle = CGFloat.pi / 2
                endAngle = CGFloat.pi
            case 3: // Bottom-right quarter
                center = CGPoint(x: rect.minX, y: rect.minY)
                startAngle = 0
                endAngle = CGFloat.pi / 2
            default:
                continue
            }
            
            context.addArc(
                center: center,
                radius: radius,
                startAngle: startAngle,
                endAngle: endAngle,
                clockwise: false
            )
        }
        
        context.strokePath()
    }
    
    private func drawGoldenRatioGrid(in frame: CGRect, context: CGContext) {
        let phi: CGFloat = 1.618033988749895
        
        // Calculate golden ratio divisions
        let goldenVertical1 = frame.width / phi
        let goldenVertical2 = frame.width - goldenVertical1
        
        let goldenHorizontal1 = frame.height / phi
        let goldenHorizontal2 = frame.height - goldenHorizontal1
        
        // Draw vertical lines
        context.move(to: CGPoint(x: frame.minX + goldenVertical1, y: frame.minY))
        context.addLine(to: CGPoint(x: frame.minX + goldenVertical1, y: frame.maxY))
        
        context.move(to: CGPoint(x: frame.minX + goldenVertical2, y: frame.minY))
        context.addLine(to: CGPoint(x: frame.minX + goldenVertical2, y: frame.maxY))
        
        // Draw horizontal lines
        context.move(to: CGPoint(x: frame.minX, y: frame.minY + goldenHorizontal1))
        context.addLine(to: CGPoint(x: frame.maxX, y: frame.minY + goldenHorizontal1))
        
        context.move(to: CGPoint(x: frame.minX, y: frame.minY + goldenHorizontal2))
        context.addLine(to: CGPoint(x: frame.maxX, y: frame.minY + goldenHorizontal2))
        
        context.strokePath()
    }
    
    private func drawDiagonals(in frame: CGRect, context: CGContext) {
        // Main diagonals
        context.move(to: CGPoint(x: frame.minX, y: frame.minY))
        context.addLine(to: CGPoint(x: frame.maxX, y: frame.maxY))
        
        context.move(to: CGPoint(x: frame.maxX, y: frame.minY))
        context.addLine(to: CGPoint(x: frame.minX, y: frame.maxY))
        
        // Triangle diagonals for dynamic composition
        context.move(to: CGPoint(x: frame.minX, y: frame.minY))
        context.addLine(to: CGPoint(x: frame.maxX, y: frame.midY))
        context.addLine(to: CGPoint(x: frame.minX, y: frame.maxY))
        
        context.move(to: CGPoint(x: frame.maxX, y: frame.minY))
        context.addLine(to: CGPoint(x: frame.minX, y: frame.midY))
        context.addLine(to: CGPoint(x: frame.maxX, y: frame.maxY))
        
        context.strokePath()
    }
}

// MARK: - CompositionOverlayRenderer

class CompositionOverlayRenderer {
    
    func drawOverlays(in rect: CGRect, guides: Set<CompositionGuide>, aspectRatio: AspectRatio, context: CGContext) {
        let activeFrame = calculateActiveFrame(in: rect, aspectRatio: aspectRatio)
        let lineWidth: CGFloat = 2.0
        let lineColor = UIColor.white.withAlphaComponent(0.8)
        
        context.setStrokeColor(lineColor.cgColor)
        context.setLineWidth(lineWidth)
        
        for guide in guides {
            drawGuide(guide, in: activeFrame, context: context)
        }
    }
    
    private func calculateActiveFrame(in rect: CGRect, aspectRatio: AspectRatio) -> CGRect {
        let targetRatio = aspectRatio.ratio
        let currentRatio = rect.width / rect.height
        
        var activeFrame = rect
        
        if aspectRatio.isLandscape {
            if currentRatio > targetRatio {
                let targetWidth = rect.height * targetRatio
                activeFrame = CGRect(
                    x: (rect.width - targetWidth) / 2,
                    y: 0,
                    width: targetWidth,
                    height: rect.height
                )
            } else {
                let targetHeight = rect.width / targetRatio
                activeFrame = CGRect(
                    x: 0,
                    y: (rect.height - targetHeight) / 2,
                    width: rect.width,
                    height: targetHeight
                )
            }
        } else {
            if currentRatio > targetRatio {
                let targetWidth = rect.height * targetRatio
                activeFrame = CGRect(
                    x: (rect.width - targetWidth) / 2,
                    y: 0,
                    width: targetWidth,
                    height: rect.height
                )
            } else {
                let targetHeight = rect.width / targetRatio
                activeFrame = CGRect(
                    x: 0,
                    y: (rect.height - targetHeight) / 2,
                    width: rect.width,
                    height: targetHeight
                )
            }
        }
        
        return activeFrame
    }
    
    private func drawGuide(_ guide: CompositionGuide, in frame: CGRect, context: CGContext) {
        // Reuse the drawing methods from CompositionOverlayView
        let overlayView = CompositionOverlayView()
        
        switch guide {
        case .ruleOfThirds:
            drawRuleOfThirds(in: frame, context: context)
        case .centerCross:
            drawCenterCross(in: frame, context: context)
        case .goldenRatio:
            drawGoldenRatio(in: frame, context: context)
        case .diagonals:
            drawDiagonals(in: frame, context: context)
        }
    }
    
    // Copy the drawing methods from CompositionOverlayView for reuse
    private func drawRuleOfThirds(in frame: CGRect, context: CGContext) {
        let thirdWidth = frame.width / 3
        let thirdHeight = frame.height / 3
        
        // Vertical lines
        context.move(to: CGPoint(x: frame.minX + thirdWidth, y: frame.minY))
        context.addLine(to: CGPoint(x: frame.minX + thirdWidth, y: frame.maxY))
        
        context.move(to: CGPoint(x: frame.minX + 2 * thirdWidth, y: frame.minY))
        context.addLine(to: CGPoint(x: frame.minX + 2 * thirdWidth, y: frame.maxY))
        
        // Horizontal lines
        context.move(to: CGPoint(x: frame.minX, y: frame.minY + thirdHeight))
        context.addLine(to: CGPoint(x: frame.maxX, y: frame.minY + thirdHeight))
        
        context.move(to: CGPoint(x: frame.minX, y: frame.minY + 2 * thirdHeight))
        context.addLine(to: CGPoint(x: frame.maxX, y: frame.minY + 2 * thirdHeight))
        
        context.strokePath()
    }
    
    private func drawCenterCross(in frame: CGRect, context: CGContext) {
        let centerX = frame.midX
        let centerY = frame.midY
        
        // Vertical center line
        context.move(to: CGPoint(x: centerX, y: frame.minY))
        context.addLine(to: CGPoint(x: centerX, y: frame.maxY))
        
        // Horizontal center line
        context.move(to: CGPoint(x: frame.minX, y: centerY))
        context.addLine(to: CGPoint(x: frame.maxX, y: centerY))
        
        context.strokePath()
    }
    
    private func drawGoldenRatio(in frame: CGRect, context: CGContext) {
        let phi: CGFloat = 1.618033988749895
        
        // Calculate golden ratio divisions
        let goldenVertical1 = frame.width / phi
        let goldenHorizontal1 = frame.height / phi
        
        // Draw vertical lines
        context.move(to: CGPoint(x: frame.minX + goldenVertical1, y: frame.minY))
        context.addLine(to: CGPoint(x: frame.minX + goldenVertical1, y: frame.maxY))
        
        // Draw horizontal lines
        context.move(to: CGPoint(x: frame.minX, y: frame.minY + goldenHorizontal1))
        context.addLine(to: CGPoint(x: frame.maxX, y: frame.minY + goldenHorizontal1))
        
        context.strokePath()
    }
    
    private func drawDiagonals(in frame: CGRect, context: CGContext) {
        // Main diagonals
        context.move(to: CGPoint(x: frame.minX, y: frame.minY))
        context.addLine(to: CGPoint(x: frame.maxX, y: frame.maxY))
        
        context.move(to: CGPoint(x: frame.maxX, y: frame.minY))
        context.addLine(to: CGPoint(x: frame.minX, y: frame.maxY))
        
        context.strokePath()
    }
}