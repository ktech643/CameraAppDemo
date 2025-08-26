//
//  CameraManager.swift
//  ComposeIQ
//
//  Camera management using AVFoundation for live preview and photo capture
//

import AVFoundation
import UIKit
import Photos

protocol CameraManagerDelegate: AnyObject {
    func cameraManager(_ manager: CameraManager, didOutput sampleBuffer: CMSampleBuffer)
    func cameraManager(_ manager: CameraManager, didCapturePhoto imageData: Data)
    func cameraManager(_ manager: CameraManager, didFailWithError error: Error)
}

class CameraManager: NSObject {
    weak var delegate: CameraManagerDelegate?
    
    let captureSession = AVCaptureSession()
    private var videoDeviceInput: AVCaptureDeviceInput?
    private let videoDataOutput = AVCaptureVideoDataOutput()
    private let photoOutput = AVCapturePhotoOutput()
    private let sessionQueue = DispatchQueue(label: "camera.session.queue")
    
    // Current camera settings
    var currentFocalLength: FocalLength = .mm50 {
        didSet {
            updateCameraConfiguration()
        }
    }
    
    override init() {
        super.init()
        setupSession()
    }
    
    private func setupSession() {
        sessionQueue.async { [weak self] in
            self?.configureSession()
        }
    }
    
    private func configureSession() {
        captureSession.beginConfiguration()
        
        // Set session preset for high quality
        if captureSession.canSetSessionPreset(.photo) {
            captureSession.sessionPreset = .photo
        }
        
        // Add video input
        setupVideoInput()
        
        // Add video output for live preview
        setupVideoOutput()
        
        // Add photo output for capture
        setupPhotoOutput()
        
        captureSession.commitConfiguration()
    }
    
    private func setupVideoInput() {
        guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera,
                                                       for: .video,
                                                       position: .back) else {
            delegate?.cameraManager(self, didFailWithError: CameraError.deviceNotFound)
            return
        }
        
        do {
            let videoDeviceInput = try AVCaptureDeviceInput(device: videoDevice)
            
            if captureSession.canAddInput(videoDeviceInput) {
                captureSession.addInput(videoDeviceInput)
                self.videoDeviceInput = videoDeviceInput
            }
        } catch {
            delegate?.cameraManager(self, didFailWithError: error)
        }
    }
    
    private func setupVideoOutput() {
        if captureSession.canAddOutput(videoDataOutput) {
            captureSession.addOutput(videoDataOutput)
            
            videoDataOutput.setSampleBufferDelegate(self, queue: sessionQueue)
            videoDataOutput.videoSettings = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
            ]
        }
    }
    
    private func setupPhotoOutput() {
        if captureSession.canAddOutput(photoOutput) {
            captureSession.addOutput(photoOutput)
            
            // Configure photo output settings
            if photoOutput.isHighResolutionCaptureEnabled {
                photoOutput.isHighResolutionCaptureEnabled = true
            }
        }
    }
    
    private func updateCameraConfiguration() {
        sessionQueue.async { [weak self] in
            self?.applyFocalLengthConfiguration()
        }
    }
    
    private func applyFocalLengthConfiguration() {
        guard let device = videoDeviceInput?.device else { return }
        
        do {
            try device.lockForConfiguration()
            
            // Calculate zoom factor based on focal length simulation
            let zoomFactor = currentFocalLength.zoomFactor
            let maxZoom = device.activeFormat.videoMaxZoomFactor
            
            if zoomFactor <= maxZoom {
                device.videoZoomFactor = zoomFactor
            }
            
            device.unlockForConfiguration()
        } catch {
            delegate?.cameraManager(self, didFailWithError: error)
        }
    }
    
    // MARK: - Public Methods
    
    func startSession() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            if !self.captureSession.isRunning {
                self.captureSession.startRunning()
            }
        }
    }
    
    func stopSession() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            if self.captureSession.isRunning {
                self.captureSession.stopRunning()
            }
        }
    }
    
    func capturePhoto() {
        let settings = AVCapturePhotoSettings()
        
        // Configure photo settings
        if photoOutput.availablePhotoCodecTypes.contains(.jpeg) {
            settings.format = [AVVideoCodecKey: AVVideoCodecType.jpeg]
        }
        
        if photoOutput.isHighResolutionCaptureEnabled {
            settings.isHighResolutionPhotoEnabled = true
        }
        
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
    
    func requestCameraPermission(completion: @escaping (Bool) -> Void) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            completion(true)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        case .denied, .restricted:
            completion(false)
        @unknown default:
            completion(false)
        }
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.delegate?.cameraManager(self, didOutput: sampleBuffer)
        }
    }
}

// MARK: - AVCapturePhotoCaptureDelegate

extension CameraManager: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error = error {
            delegate?.cameraManager(self, didFailWithError: error)
            return
        }
        
        guard let imageData = photo.fileDataRepresentation() else {
            delegate?.cameraManager(self, didFailWithError: CameraError.photoProcessingFailed)
            return
        }
        
        delegate?.cameraManager(self, didCapturePhoto: imageData)
    }
}

// MARK: - Supporting Types

enum FocalLength: String, CaseIterable {
    case mm24 = "24mm"
    case mm35 = "35mm"
    case mm50 = "50mm"
    case mm85 = "85mm"
    
    var zoomFactor: CGFloat {
        switch self {
        case .mm24:
            return 1.0  // Wide angle (no zoom)
        case .mm35:
            return 1.4  // Slight zoom
        case .mm50:
            return 2.0  // Standard lens simulation
        case .mm85:
            return 3.4  // Portrait lens simulation
        }
    }
    
    var displayName: String {
        return rawValue
    }
}

enum AspectRatio: String, CaseIterable {
    case ratio3_2 = "3:2"
    case ratio4_5 = "4:5"
    case ratio1_1 = "1:1"
    case ratio16_9 = "16:9"
    
    var value: CGFloat {
        switch self {
        case .ratio3_2:
            return 3.0 / 2.0
        case .ratio4_5:
            return 4.0 / 5.0
        case .ratio1_1:
            return 1.0
        case .ratio16_9:
            return 16.0 / 9.0
        }
    }
    
    var displayName: String {
        return rawValue
    }
}

enum CameraError: Error, LocalizedError {
    case deviceNotFound
    case photoProcessingFailed
    case permissionDenied
    
    var errorDescription: String? {
        switch self {
        case .deviceNotFound:
            return "Camera device not found"
        case .photoProcessingFailed:
            return "Failed to process photo"
        case .permissionDenied:
            return "Camera permission denied"
        }
    }
}