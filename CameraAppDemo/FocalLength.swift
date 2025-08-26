//
//  FocalLength.swift
//  ComposeIQ
//
//  Defines focal length simulation for different field-of-view effects
//

import UIKit
import AVFoundation

// MARK: - Focal Length Types

enum FocalLengthType: String, CaseIterable {
    case mm24 = "24mm"
    case mm35 = "35mm"
    case mm50 = "50mm"
    case mm85 = "85mm"
    
    /// Field of view scaling factor (relative to base camera)
    /// Lower values = more zoomed in (longer focal length effect)
    var zoomFactor: CGFloat {
        switch self {
        case .mm24: return 0.6  // Wide angle - shows more
        case .mm35: return 0.8  // Moderate wide
        case .mm50: return 1.0  // "Normal" - baseline
        case .mm85: return 1.4  // Telephoto - more zoomed
        }
    }
    
    var displayName: String {
        return self.rawValue
    }
    
    /// Description of the focal length characteristics
    var description: String {
        switch self {
        case .mm24: return "Wide angle - Great for landscapes"
        case .mm35: return "Wide - Good for environmental portraits"
        case .mm50: return "Normal - Natural perspective"
        case .mm85: return "Telephoto - Perfect for portraits"
        }
    }
}

// MARK: - Focal Length Calculator

struct FocalLengthCalculator {
    
    /// Calculate the crop rectangle for simulating a focal length
    /// Returns a normalized CGRect (0.0 to 1.0) that represents the portion of the full camera view to show
    static func calculateCropRect(for focalLength: FocalLengthType, in bounds: CGRect) -> CGRect {
        let zoomFactor = focalLength.zoomFactor
        
        // Calculate the dimensions of the cropped area
        let cropWidth = bounds.width / zoomFactor
        let cropHeight = bounds.height / zoomFactor
        
        // Center the crop area
        let cropX = (bounds.width - cropWidth) / 2
        let cropY = (bounds.height - cropHeight) / 2
        
        // Return normalized coordinates (0.0 to 1.0)
        return CGRect(
            x: cropX / bounds.width,
            y: cropY / bounds.height,
            width: cropWidth / bounds.width,
            height: cropHeight / bounds.height
        )
    }
    
    /// Calculate the video gravity and crop settings for AVCaptureVideoPreviewLayer
    static func configurePreviewLayer(_ previewLayer: AVCaptureVideoPreviewLayer, for focalLength: FocalLengthType) {
        // For focal length simulation, we'll use aspect fill and then crop the view
        previewLayer.videoGravity = .resizeAspectFill
        
        // The actual cropping will be handled by the overlay view that masks the preview
    }
    
    /// Calculate the transform to apply to simulate the focal length
    static func calculateTransform(for focalLength: FocalLengthType) -> CGAffineTransform {
        let zoomFactor = focalLength.zoomFactor
        return CGAffineTransform(scaleX: zoomFactor, y: zoomFactor)
    }
}