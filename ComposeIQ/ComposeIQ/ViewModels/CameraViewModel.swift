import SwiftUI
import Combine
import AVFoundation

/// Main view model for camera functionality
class CameraViewModel: ObservableObject {
    @Published var selectedGuides: Set<CompositionGuide> = []
    @Published var selectedAspectRatio: AspectRatio = .threeByTwo
    @Published var selectedFocalLength: FocalLength = .fifty
    @Published var currentDrill: PracticeDrill?
    @Published var showDrillPicker = false
    @Published var capturedImage: UIImage?
    @Published var showingCapturedImage = false
    @Published var saveMessage: String?
    @Published var showGuideOverlay = true
    
    let cameraService = CameraService()
    
    /// Toggle a composition guide on/off
    func toggleGuide(_ guide: CompositionGuide) {
        if selectedGuides.contains(guide) {
            selectedGuides.remove(guide)
        } else {
            selectedGuides.insert(guide)
        }
    }
    
    /// Select a practice drill
    func selectDrill(_ drill: PracticeDrill) {
        currentDrill = drill
        showDrillPicker = false
        
        // Automatically enable recommended guide if specified
        if let recommendedGuide = drill.recommendedGuide {
            selectedGuides.insert(recommendedGuide)
        }
    }
    
    /// Clear current drill
    func clearDrill() {
        currentDrill = nil
    }
    
    /// Capture photo with current settings
    func capturePhoto() {
        cameraService.capturePhoto { [weak self] image in
            guard let self = self, let image = image else { return }
            
            DispatchQueue.main.async {
                self.capturedImage = image
                self.showingCapturedImage = true
            }
        }
    }
    
    /// Save captured photo to library
    func saveCapturedPhoto() {
        guard let image = capturedImage else { return }
        
        cameraService.savePhotoToLibrary(image) { [weak self] success, error in
            DispatchQueue.main.async {
                if success {
                    self?.saveMessage = "Photo saved to library!"
                } else {
                    self?.saveMessage = "Failed to save photo: \(error?.localizedDescription ?? "Unknown error")"
                }
                
                // Clear message after delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    self?.saveMessage = nil
                }
            }
        }
    }
    
    /// Dismiss captured photo view
    func dismissCapturedPhoto() {
        showingCapturedImage = false
        capturedImage = nil
    }
    
    /// Toggle flash
    func toggleFlash() {
        cameraService.toggleFlash()
    }
}