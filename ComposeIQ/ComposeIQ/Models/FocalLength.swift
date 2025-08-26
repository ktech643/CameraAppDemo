//
//  FocalLength.swift
//  ComposeIQ
//
//  Created by ComposeIQ Team
//

import Foundation
import AVFoundation

enum FocalLength: Int, CaseIterable {
    case twentyFour = 24
    case thirtyFive = 35
    case fifty = 50
    case eightyFive = 85
    
    var displayName: String {
        return "\(self.rawValue)mm"
    }
    
    // Field of view angles (horizontal) for full frame sensor
    var fieldOfView: Float {
        switch self {
        case .twentyFour:
            return 73.7 // degrees
        case .thirtyFive:
            return 54.4
        case .fifty:
            return 39.6
        case .eightyFive:
            return 23.9
        }
    }
    
    // Calculate zoom factor relative to the device's wide angle lens
    func zoomFactor(for device: AVCaptureDevice) -> CGFloat {
        // Get the device's field of view
        let deviceFOV = device.activeFormat.videoFieldOfView
        
        // Calculate the zoom factor needed to achieve the target FOV
        // Using the relationship: tan(FOV1/2) / tan(FOV2/2) = zoom factor
        let deviceFOVRad = Double(deviceFOV) * .pi / 180.0
        let targetFOVRad = Double(fieldOfView) * .pi / 180.0
        
        let zoomFactor = tan(deviceFOVRad / 2.0) / tan(targetFOVRad / 2.0)
        
        // Clamp to device's zoom range
        let minZoom = device.minAvailableVideoZoomFactor
        let maxZoom = device.maxAvailableVideoZoomFactor
        
        return CGFloat(max(minZoom, min(maxZoom, CGFloat(zoomFactor))))
    }
    
    // Calculate crop factor for simulating focal length
    func cropFactor(baseFieldOfView: Float) -> CGFloat {
        // Calculate how much to crop based on field of view difference
        let baseFOVRad = Double(baseFieldOfView) * .pi / 180.0
        let targetFOVRad = Double(fieldOfView) * .pi / 180.0
        
        return CGFloat(tan(targetFOVRad / 2.0) / tan(baseFOVRad / 2.0))
    }
}