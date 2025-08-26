//
//  CameraService.swift
//  ComposeIQ
//
//  Created by ComposeIQ Team
//

import AVFoundation
import UIKit
import Photos

protocol CameraServiceDelegate: AnyObject {
    func cameraService(_ service: CameraService, didOutput sampleBuffer: CMSampleBuffer)
    func cameraService(_ service: CameraService, didEncounterError error: Error)
    func cameraServiceDidChangeAuthorizationStatus(_ service: CameraService)
}

class CameraService: NSObject {
    
    // MARK: - Properties
    
    weak var delegate: CameraServiceDelegate?
    
    private let captureSession = AVCaptureSession()
    private var videoDeviceInput: AVCaptureDeviceInput?
    private let videoDataOutput = AVCaptureVideoDataOutput()
    private let photoOutput = AVCapturePhotoOutput()
    private let sessionQueue = DispatchQueue(label: "com.composeiq.camera.session")
    private var setupResult: SessionSetupResult = .success
    
    private(set) var isSessionRunning = false
    var currentFocalLength: FocalLength = .thirtyFive
    
    private enum SessionSetupResult {
        case success
        case notAuthorized
        case configurationFailed
    }
    
    var previewLayer: AVCaptureVideoPreviewLayer {
        let layer = AVCaptureVideoPreviewLayer(session: captureSession)
        layer.videoGravity = .resizeAspectFill
        return layer
    }
    
    var isAuthorized: Bool {
        return AVCaptureDevice.authorizationStatus(for: .video) == .authorized
    }
    
    // MARK: - Initialization
    
    override init() {
        super.init()
        
        // Configure session
        sessionQueue.async {
            self.configureSession()
        }
    }
    
    // MARK: - Public Methods
    
    func requestCameraAuthorization(completion: @escaping (Bool) -> Void) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            completion(true)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    completion(granted)
                    self.delegate?.cameraServiceDidChangeAuthorizationStatus(self)
                }
            }
        default:
            completion(false)
        }
    }
    
    func startSession() {
        sessionQueue.async {
            switch self.setupResult {
            case .success:
                self.captureSession.startRunning()
                self.isSessionRunning = self.captureSession.isRunning
            case .notAuthorized:
                DispatchQueue.main.async {
                    self.delegate?.cameraService(self, didEncounterError: CameraError.notAuthorized)
                }
            case .configurationFailed:
                DispatchQueue.main.async {
                    self.delegate?.cameraService(self, didEncounterError: CameraError.configurationFailed)
                }
            }
        }
    }
    
    func stopSession() {
        sessionQueue.async {
            if self.setupResult == .success {
                self.captureSession.stopRunning()
                self.isSessionRunning = self.captureSession.isRunning
            }
        }
    }
    
    func capturePhoto(includeOverlay: Bool, overlayImage: UIImage?, completion: @escaping (Result<UIImage, Error>) -> Void) {
        sessionQueue.async {
            guard let videoDeviceInput = self.videoDeviceInput else {
                DispatchQueue.main.async {
                    completion(.failure(CameraError.deviceNotAvailable))
                }
                return
            }
            
            let photoSettings = AVCapturePhotoSettings()
            
            // Configure photo settings
            if videoDeviceInput.device.isFlashAvailable {
                photoSettings.flashMode = .auto
            }
            
            // Capture photo
            let photoCaptureProcessor = PhotoCaptureProcessor(includeOverlay: includeOverlay, 
                                                             overlayImage: overlayImage,
                                                             completionHandler: completion)
            self.photoOutput.capturePhoto(with: photoSettings, delegate: photoCaptureProcessor)
        }
    }
    
    func setFocalLength(_ focalLength: FocalLength) {
        currentFocalLength = focalLength
        
        sessionQueue.async {
            guard let device = self.videoDeviceInput?.device else { return }
            
            do {
                try device.lockForConfiguration()
                
                let zoomFactor = focalLength.zoomFactor(for: device)
                device.videoZoomFactor = zoomFactor
                
                device.unlockForConfiguration()
            } catch {
                print("Could not lock device for configuration: \(error)")
            }
        }
    }
    
    func switchCamera() {
        sessionQueue.async {
            guard let currentVideoDevice = self.videoDeviceInput?.device else { return }
            
            let currentPosition = currentVideoDevice.position
            let preferredPosition: AVCaptureDevice.Position = currentPosition == .back ? .front : .back
            
            let devices = AVCaptureDevice.DiscoverySession(
                deviceTypes: [.builtInWideAngleCamera, .builtInDualCamera, .builtInTrueDepthCamera],
                mediaType: .video,
                position: .unspecified
            ).devices
            
            guard let newVideoDevice = devices.first(where: { $0.position == preferredPosition }) else { return }
            
            do {
                let videoDeviceInput = try AVCaptureDeviceInput(device: newVideoDevice)
                
                self.captureSession.beginConfiguration()
                
                // Remove existing input
                if let currentInput = self.videoDeviceInput {
                    self.captureSession.removeInput(currentInput)
                }
                
                // Add new input
                if self.captureSession.canAddInput(videoDeviceInput) {
                    self.captureSession.addInput(videoDeviceInput)
                    self.videoDeviceInput = videoDeviceInput
                }
                
                self.captureSession.commitConfiguration()
                
                // Reapply focal length
                self.setFocalLength(self.currentFocalLength)
                
            } catch {
                print("Error switching camera: \(error)")
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func configureSession() {
        if setupResult != .success {
            return
        }
        
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .photo
        
        // Add video input
        do {
            var defaultVideoDevice: AVCaptureDevice?
            
            if let backCameraDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) {
                defaultVideoDevice = backCameraDevice
            }
            
            guard let videoDevice = defaultVideoDevice else {
                print("Default video device is unavailable.")
                setupResult = .configurationFailed
                captureSession.commitConfiguration()
                return
            }
            
            let videoDeviceInput = try AVCaptureDeviceInput(device: videoDevice)
            
            if captureSession.canAddInput(videoDeviceInput) {
                captureSession.addInput(videoDeviceInput)
                self.videoDeviceInput = videoDeviceInput
            } else {
                setupResult = .configurationFailed
                captureSession.commitConfiguration()
                return
            }
        } catch {
            setupResult = .configurationFailed
            captureSession.commitConfiguration()
            return
        }
        
        // Add video data output
        videoDataOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "com.composeiq.camera.videodata"))
        
        if captureSession.canAddOutput(videoDataOutput) {
            captureSession.addOutput(videoDataOutput)
            
            if let connection = videoDataOutput.connection(with: .video) {
                connection.videoOrientation = .portrait
                connection.isVideoMirrored = false
            }
        }
        
        // Add photo output
        if captureSession.canAddOutput(photoOutput) {
            captureSession.addOutput(photoOutput)
            photoOutput.isHighResolutionCaptureEnabled = true
        }
        
        captureSession.commitConfiguration()
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension CameraService: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        delegate?.cameraService(self, didOutput: sampleBuffer)
    }
}

// MARK: - Photo Capture Processor

private class PhotoCaptureProcessor: NSObject, AVCapturePhotoCaptureDelegate {
    private let includeOverlay: Bool
    private let overlayImage: UIImage?
    private let completionHandler: (Result<UIImage, Error>) -> Void
    
    init(includeOverlay: Bool, overlayImage: UIImage?, completionHandler: @escaping (Result<UIImage, Error>) -> Void) {
        self.includeOverlay = includeOverlay
        self.overlayImage = overlayImage
        self.completionHandler = completionHandler
    }
    
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error = error {
            DispatchQueue.main.async {
                self.completionHandler(.failure(error))
            }
            return
        }
        
        guard let photoData = photo.fileDataRepresentation(),
              var capturedImage = UIImage(data: photoData) else {
            DispatchQueue.main.async {
                self.completionHandler(.failure(CameraError.photoProcessingFailed))
            }
            return
        }
        
        // Add overlay if requested
        if includeOverlay, let overlay = overlayImage {
            capturedImage = capturedImage.mergeWith(overlay: overlay)
        }
        
        // Save to photo library
        PHPhotoLibrary.shared().performChanges({
            PHAssetCreationRequest.forAsset().addResource(with: .photo, data: capturedImage.jpegData(compressionQuality: 0.9)!, options: nil)
        }) { success, error in
            DispatchQueue.main.async {
                if success {
                    self.completionHandler(.success(capturedImage))
                } else {
                    self.completionHandler(.failure(error ?? CameraError.saveFailed))
                }
            }
        }
    }
}

// MARK: - Camera Errors

enum CameraError: LocalizedError {
    case notAuthorized
    case configurationFailed
    case deviceNotAvailable
    case photoProcessingFailed
    case saveFailed
    
    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Camera access not authorized"
        case .configurationFailed:
            return "Failed to configure camera"
        case .deviceNotAvailable:
            return "Camera device not available"
        case .photoProcessingFailed:
            return "Failed to process photo"
        case .saveFailed:
            return "Failed to save photo"
        }
    }
}

// MARK: - UIImage Extension

extension UIImage {
    func mergeWith(overlay: UIImage) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            self.draw(in: CGRect(origin: .zero, size: size))
            overlay.draw(in: CGRect(origin: .zero, size: size), blendMode: .normal, alpha: 1.0)
        }
    }
}