//
//  AspectRatio.swift
//  ComposeIQ
//
//  Defines aspect ratio types and their calculations
//

import UIKit

// MARK: - Aspect Ratio Types

enum AspectRatioType: String, CaseIterable {
    case threeTwo = "3:2"
    case fourFive = "4:5"
    case oneOne = "1:1"
    case sixteenNine = "16:9"
    
    var ratio: CGFloat {
        switch self {
        case .threeTwo: return 3.0 / 2.0
        case .fourFive: return 4.0 / 5.0
        case .oneOne: return 1.0
        case .sixteenNine: return 16.0 / 9.0
        }
    }
    
    var displayName: String {
        return self.rawValue
    }
}

// MARK: - Aspect Ratio Calculator

struct AspectRatioCalculator {
    
    /// Calculate the frame that should be visible for a given aspect ratio within a container
    static func calculateVisibleFrame(for aspectRatio: AspectRatioType, in containerFrame: CGRect) -> CGRect {
        let containerWidth = containerFrame.width
        let containerHeight = containerFrame.height
        let targetRatio = aspectRatio.ratio
        
        var visibleWidth: CGFloat
        var visibleHeight: CGFloat
        
        // Calculate dimensions maintaining the target aspect ratio
        if containerWidth / containerHeight > targetRatio {
            // Container is wider than target ratio, constrain by height
            visibleHeight = containerHeight
            visibleWidth = visibleHeight * targetRatio
        } else {
            // Container is taller than target ratio, constrain by width
            visibleWidth = containerWidth
            visibleHeight = visibleWidth / targetRatio
        }
        
        // Center the visible frame
        let x = (containerWidth - visibleWidth) / 2
        let y = (containerHeight - visibleHeight) / 2
        
        return CGRect(x: x, y: y, width: visibleWidth, height: visibleHeight)
    }
    
    /// Calculate the mask paths for dimming areas outside the aspect ratio
    static func calculateMaskPaths(for aspectRatio: AspectRatioType, in containerFrame: CGRect) -> [UIBezierPath] {
        let visibleFrame = calculateVisibleFrame(for: aspectRatio, in: containerFrame)
        var maskPaths: [UIBezierPath] = []
        
        // Top mask
        if visibleFrame.minY > 0 {
            let topRect = CGRect(x: 0, y: 0, width: containerFrame.width, height: visibleFrame.minY)
            maskPaths.append(UIBezierPath(rect: topRect))
        }
        
        // Bottom mask
        if visibleFrame.maxY < containerFrame.height {
            let bottomRect = CGRect(x: 0, y: visibleFrame.maxY, width: containerFrame.width, height: containerFrame.height - visibleFrame.maxY)
            maskPaths.append(UIBezierPath(rect: bottomRect))
        }
        
        // Left mask
        if visibleFrame.minX > 0 {
            let leftRect = CGRect(x: 0, y: visibleFrame.minY, width: visibleFrame.minX, height: visibleFrame.height)
            maskPaths.append(UIBezierPath(rect: leftRect))
        }
        
        // Right mask
        if visibleFrame.maxX < containerFrame.width {
            let rightRect = CGRect(x: visibleFrame.maxX, y: visibleFrame.minY, width: containerFrame.width - visibleFrame.maxX, height: visibleFrame.height)
            maskPaths.append(UIBezierPath(rect: rightRect))
        }
        
        return maskPaths
    }
}