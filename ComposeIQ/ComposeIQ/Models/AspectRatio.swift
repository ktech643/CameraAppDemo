//
//  AspectRatio.swift
//  ComposeIQ
//
//  Created by ComposeIQ Team
//

import Foundation
import UIKit

enum AspectRatio: String, CaseIterable {
    case threeByTwo = "3:2"
    case fourByFive = "4:5"
    case oneByOne = "1:1"
    case sixteenByNine = "16:9"
    
    var ratio: CGFloat {
        switch self {
        case .threeByTwo:
            return 3.0 / 2.0
        case .fourByFive:
            return 4.0 / 5.0
        case .oneByOne:
            return 1.0
        case .sixteenByNine:
            return 16.0 / 9.0
        }
    }
    
    var icon: String {
        switch self {
        case .threeByTwo:
            return "rectangle"
        case .fourByFive:
            return "rectangle.portrait"
        case .oneByOne:
            return "square"
        case .sixteenByNine:
            return "rectangle.fill"
        }
    }
    
    // Calculate the frame for the camera preview with letterboxing
    func calculatePreviewFrame(for containerSize: CGSize) -> CGRect {
        let containerRatio = containerSize.width / containerSize.height
        var previewFrame = CGRect(origin: .zero, size: containerSize)
        
        if ratio > containerRatio {
            // Letterbox top and bottom
            let height = containerSize.width / ratio
            let yOffset = (containerSize.height - height) / 2.0
            previewFrame = CGRect(x: 0, y: yOffset, width: containerSize.width, height: height)
        } else if ratio < containerRatio {
            // Letterbox left and right
            let width = containerSize.height * ratio
            let xOffset = (containerSize.width - width) / 2.0
            previewFrame = CGRect(x: xOffset, y: 0, width: width, height: containerSize.height)
        }
        
        return previewFrame
    }
    
    // Calculate the letterbox mask paths
    func calculateLetterboxPaths(for containerSize: CGSize) -> [UIBezierPath] {
        let previewFrame = calculatePreviewFrame(for: containerSize)
        var paths: [UIBezierPath] = []
        
        // Top letterbox
        if previewFrame.minY > 0 {
            let topPath = UIBezierPath(rect: CGRect(x: 0, y: 0, width: containerSize.width, height: previewFrame.minY))
            paths.append(topPath)
        }
        
        // Bottom letterbox
        if previewFrame.maxY < containerSize.height {
            let bottomPath = UIBezierPath(rect: CGRect(x: 0, y: previewFrame.maxY, width: containerSize.width, height: containerSize.height - previewFrame.maxY))
            paths.append(bottomPath)
        }
        
        // Left letterbox
        if previewFrame.minX > 0 {
            let leftPath = UIBezierPath(rect: CGRect(x: 0, y: 0, width: previewFrame.minX, height: containerSize.height))
            paths.append(leftPath)
        }
        
        // Right letterbox
        if previewFrame.maxX < containerSize.width {
            let rightPath = UIBezierPath(rect: CGRect(x: previewFrame.maxX, y: 0, width: containerSize.width - previewFrame.maxX, height: containerSize.height))
            paths.append(rightPath)
        }
        
        return paths
    }
}