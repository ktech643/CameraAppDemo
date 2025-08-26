import AVFoundation
import UIKit
import Photos

/// Manages camera session and photo capture
class CameraService: NSObject, ObservableObject {
    @Published var captureSession: AVCaptureSession?
    @Published var isSessionRunning = false
    @Published var permissionGranted = false
    @Published var flashMode: AVCaptureDevice.FlashMode = .off
    
    private var photoOutput = AVCapturePhotoOutput()
    private var sessionQueue = DispatchQueue(label: "camera.session.queue")
    private var currentDevice: AVCaptureDevice?
    
    private var photoCompletionHandler: ((UIImage?) -> Void)?
    
    override init() {
        super.init()
        checkPermissions()
    }
    
    /// Check and request camera permissions
    func checkPermissions() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            permissionGranted = true
            setupSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.permissionGranted = granted
                    if granted {
                        self?.setupSession()
                    }
                }
            }
        default:
            permissionGranted = false
        }
    }
    
    /// Configure the capture session
    private func setupSession() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            
            let session = AVCaptureSession()
            session.beginConfiguration()
            
            // Configure session preset
            if session.canSetSessionPreset(.photo) {
                session.sessionPreset = .photo
            }
            
            // Add video input
            guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
                print("No camera available")
                session.commitConfiguration()
                return
            }
            
            self.currentDevice = camera
            
            do {
                let input = try AVCaptureDeviceInput(device: camera)
                if session.canAddInput(input) {
                    session.addInput(input)
                }
                
                // Add photo output
                if session.canAddOutput(self.photoOutput) {
                    session.addOutput(self.photoOutput)
                    self.photoOutput.isHighResolutionCaptureEnabled = true
                }
                
                session.commitConfiguration()
                
                DispatchQueue.main.async {
                    self.captureSession = session
                }
            } catch {
                print("Error setting up camera: \(error)")
                session.commitConfiguration()
            }
        }
    }
    
    /// Start the camera session
    func startSession() {
        sessionQueue.async { [weak self] in
            guard let self = self, let session = self.captureSession else { return }
            if !session.isRunning {
                session.startRunning()
                DispatchQueue.main.async {
                    self.isSessionRunning = true
                }
            }
        }
    }
    
    /// Stop the camera session
    func stopSession() {
        sessionQueue.async { [weak self] in
            guard let self = self, let session = self.captureSession else { return }
            if session.isRunning {
                session.stopRunning()
                DispatchQueue.main.async {
                    self.isSessionRunning = false
                }
            }
        }
    }
    
    /// Capture a photo
    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        photoCompletionHandler = completion
        
        let settings = AVCapturePhotoSettings()
        settings.flashMode = flashMode
        
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
    
    /// Toggle flash mode
    func toggleFlash() {
        flashMode = flashMode == .off ? .on : .off
    }
    
    /// Save photo to library
    func savePhotoToLibrary(_ image: UIImage, completion: @escaping (Bool, Error?) -> Void) {
        PHPhotoLibrary.requestAuthorization { status in
            guard status == .authorized else {
                completion(false, NSError(domain: "ComposeIQ", code: -1, userInfo: [NSLocalizedDescriptionKey: "Photo library access denied"]))
                return
            }
            
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }) { success, error in
                DispatchQueue.main.async {
                    completion(success, error)
                }
            }
        }
    }
}

// MARK: - AVCapturePhotoCaptureDelegate
extension CameraService: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error = error {
            print("Error capturing photo: \(error)")
            photoCompletionHandler?(nil)
            return
        }
        
        guard let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else {
            photoCompletionHandler?(nil)
            return
        }
        
        photoCompletionHandler?(image)
    }
}