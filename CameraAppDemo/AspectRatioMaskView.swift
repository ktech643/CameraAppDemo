//
//  AspectRatioMaskView.swift
//  ComposeIQ
//
//  Created by Jahan on 8/26/25.
//

import UIKit

class AspectRatioMaskView: UIView {
    
    var aspectRatio: AspectRatio = .fourByFive {
        didSet {
            updateMask()
        }
    }
    
    private let maskColor = UIColor.black.withAlphaComponent(0.6)
    private var maskLayers: [CALayer] = []
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        backgroundColor = .clear
        isUserInteractionEnabled = false
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        updateMask()
    }
    
    private func updateMask() {
        // Remove existing mask layers
        maskLayers.forEach { $0.removeFromSuperlayer() }
        maskLayers.removeAll()
        
        let activeFrame = calculateActiveFrame()
        createMaskLayers(excludingFrame: activeFrame)
    }
    
    private func calculateActiveFrame() -> CGRect {
        let targetRatio = aspectRatio.ratio
        let currentRatio = bounds.width / bounds.height
        
        var activeFrame = bounds
        
        if aspectRatio.isLandscape {
            // Landscape aspect ratio
            if currentRatio > targetRatio {
                // Screen is wider than target, letterbox horizontally
                let targetWidth = bounds.height * targetRatio
                activeFrame = CGRect(
                    x: (bounds.width - targetWidth) / 2,
                    y: 0,
                    width: targetWidth,
                    height: bounds.height
                )
            } else {
                // Screen is taller than target, letterbox vertically
                let targetHeight = bounds.width / targetRatio
                activeFrame = CGRect(
                    x: 0,
                    y: (bounds.height - targetHeight) / 2,
                    width: bounds.width,
                    height: targetHeight
                )
            }
        } else {
            // Portrait aspect ratio
            if currentRatio > targetRatio {
                // Screen is wider than target, letterbox horizontally
                let targetWidth = bounds.height * targetRatio
                activeFrame = CGRect(
                    x: (bounds.width - targetWidth) / 2,
                    y: 0,
                    width: targetWidth,
                    height: bounds.height
                )
            } else {
                // Screen is taller than target, letterbox vertically
                let targetHeight = bounds.width / targetRatio
                activeFrame = CGRect(
                    x: 0,
                    y: (bounds.height - targetHeight) / 2,
                    width: bounds.width,
                    height: targetHeight
                )
            }
        }
        
        return activeFrame
    }
    
    private func createMaskLayers(excludingFrame activeFrame: CGRect) {
        // Create mask layers for areas outside the active frame
        
        // Top mask (if needed)
        if activeFrame.minY > bounds.minY {
            let topMask = CALayer()
            topMask.frame = CGRect(
                x: bounds.minX,
                y: bounds.minY,
                width: bounds.width,
                height: activeFrame.minY
            )
            topMask.backgroundColor = maskColor.cgColor
            layer.addSublayer(topMask)
            maskLayers.append(topMask)
        }
        
        // Bottom mask (if needed)
        if activeFrame.maxY < bounds.maxY {
            let bottomMask = CALayer()
            bottomMask.frame = CGRect(
                x: bounds.minX,
                y: activeFrame.maxY,
                width: bounds.width,
                height: bounds.maxY - activeFrame.maxY
            )
            bottomMask.backgroundColor = maskColor.cgColor
            layer.addSublayer(bottomMask)
            maskLayers.append(bottomMask)
        }
        
        // Left mask (if needed)
        if activeFrame.minX > bounds.minX {
            let leftMask = CALayer()
            leftMask.frame = CGRect(
                x: bounds.minX,
                y: activeFrame.minY,
                width: activeFrame.minX,
                height: activeFrame.height
            )
            leftMask.backgroundColor = maskColor.cgColor
            layer.addSublayer(leftMask)
            maskLayers.append(leftMask)
        }
        
        // Right mask (if needed)
        if activeFrame.maxX < bounds.maxX {
            let rightMask = CALayer()
            rightMask.frame = CGRect(
                x: activeFrame.maxX,
                y: activeFrame.minY,
                width: bounds.maxX - activeFrame.maxX,
                height: activeFrame.height
            )
            rightMask.backgroundColor = maskColor.cgColor
            layer.addSublayer(rightMask)
            maskLayers.append(rightMask)
        }
        
        // Add subtle border around active area
        addActiveBorder(around: activeFrame)
    }
    
    private func addActiveBorder(around frame: CGRect) {
        let borderLayer = CALayer()
        borderLayer.frame = frame
        borderLayer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        borderLayer.borderWidth = 1.0
        borderLayer.fillColor = UIColor.clear.cgColor
        layer.addSublayer(borderLayer)
        maskLayers.append(borderLayer)
    }
    
    // MARK: - Animation Methods
    
    func animateToAspectRatio(_ newRatio: AspectRatio) {
        let oldActiveFrame = calculateActiveFrame()
        aspectRatio = newRatio
        let newActiveFrame = calculateActiveFrame()
        
        // Animate the transition
        CATransaction.begin()
        CATransaction.setAnimationDuration(0.3)
        CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .easeInEaseOut))
        
        // Remove old layers with fade out
        for layer in maskLayers {
            let fadeAnimation = CABasicAnimation(keyPath: "opacity")
            fadeAnimation.fromValue = 1.0
            fadeAnimation.toValue = 0.0
            fadeAnimation.duration = 0.15
            layer.add(fadeAnimation, forKey: "fadeOut")
        }
        
        // Add new layers after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            self.updateMask()
            
            // Fade in new layers
            for layer in self.maskLayers {
                layer.opacity = 0.0
                let fadeInAnimation = CABasicAnimation(keyPath: "opacity")
                fadeInAnimation.fromValue = 0.0
                fadeInAnimation.toValue = 1.0
                fadeInAnimation.duration = 0.15
                layer.add(fadeInAnimation, forKey: "fadeIn")
                layer.opacity = 1.0
            }
        }
        
        CATransaction.commit()
    }
    
    // MARK: - Utility Methods
    
    func getActiveFrame() -> CGRect {
        return calculateActiveFrame()
    }
    
    func isPointInActiveArea(_ point: CGPoint) -> Bool {
        let activeFrame = calculateActiveFrame()
        return activeFrame.contains(point)
    }
    
    func convertPointToActiveFrame(_ point: CGPoint) -> CGPoint {
        let activeFrame = calculateActiveFrame()
        return CGPoint(
            x: point.x - activeFrame.minX,
            y: point.y - activeFrame.minY
        )
    }
    
    func getActiveFrameInsets() -> UIEdgeInsets {
        let activeFrame = calculateActiveFrame()
        return UIEdgeInsets(
            top: activeFrame.minY - bounds.minY,
            left: activeFrame.minX - bounds.minX,
            bottom: bounds.maxY - activeFrame.maxY,
            right: bounds.maxX - activeFrame.maxX
        )
    }
}

// MARK: - AspectRatioMaskView Extensions

extension AspectRatioMaskView {
    
    /// Returns the cropped image data for the given aspect ratio
    func cropImage(_ image: UIImage) -> UIImage? {
        let activeFrame = calculateActiveFrame()
        let scale = image.scale
        
        // Calculate crop rectangle in image coordinates
        let imageSize = image.size
        let viewSize = bounds.size
        
        let scaleX = imageSize.width / viewSize.width
        let scaleY = imageSize.height / viewSize.height
        
        let cropRect = CGRect(
            x: activeFrame.minX * scaleX,
            y: activeFrame.minY * scaleY,
            width: activeFrame.width * scaleX,
            height: activeFrame.height * scaleY
        )
        
        guard let cgImage = image.cgImage?.cropping(to: cropRect) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage, scale: scale, orientation: image.imageOrientation)
    }
    
    /// Returns aspect ratio information for UI display
    var aspectRatioInfo: (ratio: CGFloat, displayName: String, isLandscape: Bool) {
        return (aspectRatio.ratio, aspectRatio.displayName, aspectRatio.isLandscape)
    }
}