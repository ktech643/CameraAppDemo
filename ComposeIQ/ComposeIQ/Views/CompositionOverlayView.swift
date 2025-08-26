//
//  CompositionOverlayView.swift
//  ComposeIQ
//
//  Created by ComposeIQ Team
//

import UIKit

class CompositionOverlayView: UIView {
    
    // MARK: - Properties
    
    var currentGuide: CompositionGuide = .ruleOfThirds {
        didSet {
            setNeedsDisplay()
        }
    }
    
    var activeFrame: CGRect = .zero {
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
        
        // Use active frame if set, otherwise use full bounds
        let drawingRect = activeFrame.isEmpty ? bounds : activeFrame
        
        // Draw the current guide
        currentGuide.drawGuide(in: drawingRect, context: context)
    }
}