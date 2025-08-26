//
//  AspectRatioMaskView.swift
//  ComposeIQ
//
//  Created by ComposeIQ Team
//

import UIKit

class AspectRatioMaskView: UIView {
    
    // MARK: - Properties
    
    var currentAspectRatio: AspectRatio = .threeByTwo {
        didSet {
            setNeedsDisplay()
        }
    }
    
    var maskColor: UIColor = UIColor.black.withAlphaComponent(0.8) {
        didSet {
            setNeedsDisplay()
        }
    }
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw
    }
    
    // MARK: - Drawing
    
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        // Get letterbox paths
        let letterboxPaths = currentAspectRatio.calculateLetterboxPaths(for: bounds.size)
        
        // Draw letterbox masks
        context.setFillColor(maskColor.cgColor)
        
        for path in letterboxPaths {
            context.addPath(path.cgPath)
            context.fillPath()
        }
        
        // Draw subtle border around active area
        let activeFrame = currentAspectRatio.calculatePreviewFrame(for: bounds.size)
        context.setStrokeColor(UIColor.white.withAlphaComponent(0.3).cgColor)
        context.setLineWidth(1.0)
        context.stroke(activeFrame)
    }
}