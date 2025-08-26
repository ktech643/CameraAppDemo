//
//  PhotoCaptureProcessor.swift
//  ComposeIQ
//
//  Handles photo processing with overlay rendering for saved images
//

import UIKit
import CoreGraphics

class PhotoCaptureProcessor {
    
    /// Renders the composition overlays on top of a captured image
    static func addOverlaysToImage(_ image: UIImage, 
                                   activeGuides: Set<CompositionGuideType>,
                                   aspectRatio: AspectRatioType,
                                   focalLength: FocalLengthType,
                                   currentDrill: PracticeDrill?) -> UIImage {
        
        let imageSize = image.size
        
        // Create a graphics context
        UIGraphicsBeginImageContextWithOptions(imageSize, false, image.scale)
        defer { UIGraphicsEndImageContext() }
        
        guard let context = UIGraphicsGetCurrentContext() else { return image }
        
        // Draw the original image
        image.draw(at: .zero)
        
        // Calculate the visible frame based on aspect ratio and focal length
        let visibleFrame = calculateVisibleFrame(for: aspectRatio, focalLength: focalLength, in: CGRect(origin: .zero, size: imageSize))
        
        // Draw aspect ratio masks
        drawAspectRatioMasks(for: aspectRatio, in: CGRect(origin: .zero, size: imageSize), visibleFrame: visibleFrame, context: context)
        
        // Draw composition guides
        for guide in activeGuides {
            CompositionGuideRenderer.drawGuide(guide, in: visibleFrame, context: context)
        }
        
        // Draw drill information if active
        if let drill = currentDrill {
            drawDrillInfo(drill, in: CGRect(origin: .zero, size: imageSize), context: context)
        }
        
        // Get the combined image
        guard let finalImage = UIGraphicsGetImageFromCurrentImageContext() else { return image }
        return finalImage
    }
    
    private static func calculateVisibleFrame(for aspectRatio: AspectRatioType, focalLength: FocalLengthType, in bounds: CGRect) -> CGRect {
        // Calculate aspect ratio frame
        let aspectRatioFrame = AspectRatioCalculator.calculateVisibleFrame(for: aspectRatio, in: bounds)
        
        // Apply focal length cropping
        let focalLengthCrop = FocalLengthCalculator.calculateCropRect(for: focalLength, in: aspectRatioFrame)
        
        return CGRect(
            x: aspectRatioFrame.origin.x + (focalLengthCrop.origin.x * aspectRatioFrame.width),
            y: aspectRatioFrame.origin.y + (focalLengthCrop.origin.y * aspectRatioFrame.height),
            width: focalLengthCrop.width * aspectRatioFrame.width,
            height: focalLengthCrop.height * aspectRatioFrame.height
        )
    }
    
    private static func drawAspectRatioMasks(for aspectRatio: AspectRatioType, in bounds: CGRect, visibleFrame: CGRect, context: CGContext) {
        context.saveGState()
        
        context.setFillColor(UIColor.black.withAlphaComponent(0.3).cgColor)
        
        let maskPaths = AspectRatioCalculator.calculateMaskPaths(for: aspectRatio, in: bounds)
        for path in maskPaths {
            context.addPath(path.cgPath)
            context.fillPath()
        }
        
        context.restoreGState()
    }
    
    private static func drawDrillInfo(_ drill: PracticeDrill, in bounds: CGRect, context: CGContext) {
        context.saveGState()
        
        // Create drill info text
        let text = "\(drill.title)\n\(drill.difficulty.rawValue)"
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 24, weight: .bold),
            .foregroundColor: UIColor.white,
            .strokeColor: UIColor.black,
            .strokeWidth: -2
        ]
        
        let attributedString = NSAttributedString(string: text, attributes: attributes)
        let textSize = attributedString.size()
        
        // Position at top-left corner
        let textRect = CGRect(
            x: 20,
            y: 40,
            width: textSize.width,
            height: textSize.height
        )
        
        // Draw background
        context.setFillColor(UIColor.black.withAlphaComponent(0.6).cgColor)
        let backgroundRect = textRect.insetBy(dx: -10, dy: -5)
        context.fillEllipse(in: backgroundRect)
        
        // Draw text
        attributedString.draw(in: textRect)
        
        context.restoreGState()
    }
}

// MARK: - Enhanced Visual Feedback

extension UIView {
    
    /// Adds a subtle animation to indicate button press
    func animatePress(completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.1, animations: {
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1, animations: {
                self.transform = CGAffineTransform.identity
            }) { _ in
                completion?()
            }
        }
    }
    
    /// Adds a pulse animation for active states
    func addPulseAnimation() {
        let pulse = CABasicAnimation(keyPath: "transform.scale")
        pulse.duration = 1.0
        pulse.fromValue = 1.0
        pulse.toValue = 1.1
        pulse.autoreverses = true
        pulse.repeatCount = Float.infinity
        pulse.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        layer.add(pulse, forKey: "pulse")
    }
    
    /// Removes pulse animation
    func removePulseAnimation() {
        layer.removeAnimation(forKey: "pulse")
    }
}