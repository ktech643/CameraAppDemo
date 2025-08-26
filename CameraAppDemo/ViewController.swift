//
//  ViewController.swift
//  ComposeIQ
//
//  Main camera view controller implementing all ComposeIQ features
//

import UIKit
import AVFoundation
import Photos

class ViewController: UIViewController {
    
    // MARK: - Camera Properties
    
    private var captureSession: AVCaptureSession!
    private var previewLayer: AVCaptureVideoPreviewLayer!
    private var photoOutput: AVCapturePhotoOutput!
    private var cameraDevice: AVCaptureDevice?
    
    // MARK: - UI Components
    
    private let overlayView = CameraOverlayView()
    
    // Bottom toolbar
    private let bottomToolbar: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        return view
    }()
    
    private let shutterButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = .white
        button.layer.cornerRadius = 35
        button.layer.borderWidth = 4
        button.layer.borderColor = UIColor.systemTeal.cgColor
        return button
    }()
    
    private let aspectRatioButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("3:2", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = UIColor.systemTeal.withAlphaComponent(0.8)
        button.layer.cornerRadius = 8
        return button
    }()
    
    // Side toolbar
    private let sideToolbar: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        return view
    }()
    
    private let guideStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .center
        return stack
    }()
    
    private let drillButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Drills", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        button.backgroundColor = UIColor.systemTeal.withAlphaComponent(0.8)
        button.layer.cornerRadius = 8
        return button
    }()
    
    private let focalLengthButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("50mm", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        button.backgroundColor = UIColor.systemTeal.withAlphaComponent(0.8)
        button.layer.cornerRadius = 8
        return button
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        checkCameraPermissions()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if captureSession?.isRunning == false {
            DispatchQueue.global(qos: .background).async {
                self.captureSession?.startRunning()
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if captureSession?.isRunning == true {
            DispatchQueue.global(qos: .background).async {
                self.captureSession?.stopRunning()
            }
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        view.backgroundColor = .black
        
        // Add overlay view
        view.addSubview(overlayView)
        overlayView.translatesAutoresizingMaskIntoConstraints = false
        
        // Add toolbars
        view.addSubview(bottomToolbar)
        view.addSubview(sideToolbar)
        bottomToolbar.translatesAutoresizingMaskIntoConstraints = false
        sideToolbar.translatesAutoresizingMaskIntoConstraints = false
        
        // Setup bottom toolbar
        setupBottomToolbar()
        
        // Setup side toolbar
        setupSideToolbar()
        
        // Setup constraints
        setupConstraints()
        
        // Setup button actions
        setupActions()
    }
    
    private func setupBottomToolbar() {
        bottomToolbar.addSubview(shutterButton)
        bottomToolbar.addSubview(aspectRatioButton)
        
        shutterButton.translatesAutoresizingMaskIntoConstraints = false
        aspectRatioButton.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private func setupSideToolbar() {
        // Add composition guide buttons
        setupGuideButtons()
        
        sideToolbar.addSubview(guideStackView)
        sideToolbar.addSubview(drillButton)
        sideToolbar.addSubview(focalLengthButton)
        
        guideStackView.translatesAutoresizingMaskIntoConstraints = false
        drillButton.translatesAutoresizingMaskIntoConstraints = false
        focalLengthButton.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private func setupGuideButtons() {
        for guide in CompositionGuideType.allCases {
            let button = createGuideButton(for: guide)
            guideStackView.addArrangedSubview(button)
        }
    }
    
    private func createGuideButton(for guide: CompositionGuideType) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(guide.rawValue.prefix(1).uppercased(), for: .normal) // First letter
        button.setTitleColor(.white, for: .normal)
        button.setTitleColor(.systemTeal, for: .selected)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        button.layer.cornerRadius = 20
        button.tag = CompositionGuideType.allCases.firstIndex(of: guide) ?? 0
        
        button.addTarget(self, action: #selector(guideButtonTapped(_:)), for: .touchUpInside)
        
        return button
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Overlay view (full screen)
            overlayView.topAnchor.constraint(equalTo: view.topAnchor),
            overlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Bottom toolbar
            bottomToolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomToolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomToolbar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            bottomToolbar.heightAnchor.constraint(equalToConstant: 100),
            
            // Shutter button (centered in bottom toolbar)
            shutterButton.centerXAnchor.constraint(equalTo: bottomToolbar.centerXAnchor),
            shutterButton.centerYAnchor.constraint(equalTo: bottomToolbar.centerYAnchor),
            shutterButton.widthAnchor.constraint(equalToConstant: 70),
            shutterButton.heightAnchor.constraint(equalToConstant: 70),
            
            // Aspect ratio button (left of shutter)
            aspectRatioButton.trailingAnchor.constraint(equalTo: shutterButton.leadingAnchor, constant: -30),
            aspectRatioButton.centerYAnchor.constraint(equalTo: shutterButton.centerYAnchor),
            aspectRatioButton.widthAnchor.constraint(equalToConstant: 60),
            aspectRatioButton.heightAnchor.constraint(equalToConstant: 40),
            
            // Side toolbar
            sideToolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            sideToolbar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 60),
            sideToolbar.bottomAnchor.constraint(equalTo: bottomToolbar.topAnchor, constant: -20),
            sideToolbar.widthAnchor.constraint(equalToConstant: 60),
            
            // Guide stack view
            guideStackView.centerXAnchor.constraint(equalTo: sideToolbar.centerXAnchor),
            guideStackView.topAnchor.constraint(equalTo: sideToolbar.topAnchor, constant: 20),
            
            // Focal length button
            focalLengthButton.centerXAnchor.constraint(equalTo: sideToolbar.centerXAnchor),
            focalLengthButton.bottomAnchor.constraint(equalTo: drillButton.topAnchor, constant: -12),
            focalLengthButton.widthAnchor.constraint(equalToConstant: 50),
            focalLengthButton.heightAnchor.constraint(equalToConstant: 40),
            
            // Drill button
            drillButton.centerXAnchor.constraint(equalTo: sideToolbar.centerXAnchor),
            drillButton.bottomAnchor.constraint(equalTo: sideToolbar.bottomAnchor, constant: -20),
            drillButton.widthAnchor.constraint(equalToConstant: 50),
            drillButton.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        // Guide button constraints
        for case let button as UIButton in guideStackView.arrangedSubviews {
            NSLayoutConstraint.activate([
                button.widthAnchor.constraint(equalToConstant: 40),
                button.heightAnchor.constraint(equalToConstant: 40)
            ])
        }
    }
    
    private func setupActions() {
        shutterButton.addTarget(self, action: #selector(capturePhoto), for: .touchUpInside)
        aspectRatioButton.addTarget(self, action: #selector(aspectRatioButtonTapped), for: .touchUpInside)
        drillButton.addTarget(self, action: #selector(drillButtonTapped), for: .touchUpInside)
        focalLengthButton.addTarget(self, action: #selector(focalLengthButtonTapped), for: .touchUpInside)
    }
    
    // MARK: - Camera Setup
    
    private func checkCameraPermissions() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            setupCamera()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted {
                        self.setupCamera()
                    } else {
                        self.showPermissionAlert()
                    }
                }
            }
        case .denied, .restricted:
            showPermissionAlert()
        @unknown default:
            showPermissionAlert()
        }
    }
    
    private func setupCamera() {
        captureSession = AVCaptureSession()
        captureSession.sessionPreset = .photo
        
        guard let backCamera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            print("Unable to access back camera")
            return
        }
        
        cameraDevice = backCamera
        
        do {
            let input = try AVCaptureDeviceInput(device: backCamera)
            
            if captureSession.canAddInput(input) {
                captureSession.addInput(input)
            }
            
            photoOutput = AVCapturePhotoOutput()
            if captureSession.canAddOutput(photoOutput) {
                captureSession.addOutput(photoOutput)
            }
            
            setupPreviewLayer()
            
            DispatchQueue.global(qos: .background).async {
                self.captureSession.startRunning()
            }
            
        } catch {
            print("Error setting up camera: \(error)")
        }
    }
    
    private func setupPreviewLayer() {
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = view.bounds
        
        view.layer.insertSublayer(previewLayer, at: 0)
    }
    
    private func showPermissionAlert() {
        let alert = UIAlertController(
            title: "Camera Permission Required",
            message: "ComposeIQ needs camera access to help you practice photography composition. Please enable camera access in Settings.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(settingsUrl)
            }
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    // MARK: - Action Methods
    
    @objc private func capturePhoto() {
        // Add visual feedback
        shutterButton.animatePress()
        
        // Flash effect
        let flashView = UIView(frame: view.bounds)
        flashView.backgroundColor = .white
        flashView.alpha = 0
        view.addSubview(flashView)
        
        UIView.animate(withDuration: 0.1, animations: {
            flashView.alpha = 0.8
        }) { _ in
            UIView.animate(withDuration: 0.2, animations: {
                flashView.alpha = 0
            }) { _ in
                flashView.removeFromSuperview()
            }
        }
        
        let settings = AVCapturePhotoSettings()
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
    
    @objc private func guideButtonTapped(_ sender: UIButton) {
        sender.animatePress()
        
        let guideIndex = sender.tag
        guard guideIndex < CompositionGuideType.allCases.count else { return }
        
        let guide = CompositionGuideType.allCases[guideIndex]
        overlayView.toggleGuide(guide)
        
        // Update button appearance
        sender.isSelected = overlayView.isGuideActive(guide)
        updateGuideButtonAppearance(sender)
        
        // Add pulse animation for active guides
        if sender.isSelected {
            sender.addPulseAnimation()
        } else {
            sender.removePulseAnimation()
        }
    }
    
    @objc private func aspectRatioButtonTapped() {
        let actionSheet = UIAlertController(title: "Select Aspect Ratio", message: nil, preferredStyle: .actionSheet)
        
        for aspectRatio in AspectRatioType.allCases {
            let action = UIAlertAction(title: aspectRatio.displayName, style: .default) { _ in
                self.setAspectRatio(aspectRatio)
            }
            actionSheet.addAction(action)
        }
        
        actionSheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // For iPad
        if let popover = actionSheet.popoverPresentationController {
            popover.sourceView = aspectRatioButton
            popover.sourceRect = aspectRatioButton.bounds
        }
        
        present(actionSheet, animated: true)
    }
    
    @objc private func focalLengthButtonTapped() {
        let actionSheet = UIAlertController(title: "Select Focal Length", message: nil, preferredStyle: .actionSheet)
        
        for focalLength in FocalLengthType.allCases {
            let action = UIAlertAction(title: "\(focalLength.displayName) - \(focalLength.description)", style: .default) { _ in
                self.setFocalLength(focalLength)
            }
            actionSheet.addAction(action)
        }
        
        actionSheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // For iPad
        if let popover = actionSheet.popoverPresentationController {
            popover.sourceView = focalLengthButton
            popover.sourceRect = focalLengthButton.bounds
        }
        
        present(actionSheet, animated: true)
    }
    
    @objc private func drillButtonTapped() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let drillsVC = storyboard.instantiateViewController(withIdentifier: "DrillsViewController") as? DrillsViewController {
            drillsVC.delegate = self
            let navController = UINavigationController(rootViewController: drillsVC)
            present(navController, animated: true)
        } else {
            // Fallback - show a simple drill selection
            showSimpleDrillSelection()
        }
    }
    
    // MARK: - Helper Methods
    
    private func setAspectRatio(_ aspectRatio: AspectRatioType) {
        overlayView.setAspectRatio(aspectRatio)
        aspectRatioButton.setTitle(aspectRatio.displayName, for: .normal)
    }
    
    private func setFocalLength(_ focalLength: FocalLengthType) {
        overlayView.setFocalLength(focalLength)
        focalLengthButton.setTitle(focalLength.displayName, for: .normal)
    }
    
    private func updateGuideButtonAppearance(_ button: UIButton) {
        if button.isSelected {
            button.backgroundColor = UIColor.systemTeal.withAlphaComponent(0.8)
            button.setTitleColor(.white, for: .normal)
        } else {
            button.backgroundColor = UIColor.white.withAlphaComponent(0.2)
            button.setTitleColor(.white, for: .normal)
        }
    }
    
    private func showSimpleDrillSelection() {
        let actionSheet = UIAlertController(title: "Practice Drills", message: "Select a composition exercise", preferredStyle: .actionSheet)
        
        let drillManager = DrillManager.shared
        for drill in drillManager.getAllDrills().prefix(5) { // Show first 5 drills
            let action = UIAlertAction(title: drill.title, style: .default) { _ in
                drillManager.activateDrill(drill)
                self.overlayView.setDrill(drill)
            }
            actionSheet.addAction(action)
        }
        
        actionSheet.addAction(UIAlertAction(title: "Clear Drill", style: .destructive) { _ in
            drillManager.deactivateCurrentDrill()
            self.overlayView.setDrill(nil)
        })
        
        actionSheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // For iPad
        if let popover = actionSheet.popoverPresentationController {
            popover.sourceView = drillButton
            popover.sourceRect = drillButton.bounds
        }
        
        present(actionSheet, animated: true)
    }
}

// MARK: - AVCapturePhotoCaptureDelegate

extension ViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard error == nil else {
            print("Error capturing photo: \(error!)")
            return
        }
        
        guard let imageData = photo.fileDataRepresentation() else {
            print("Error: Could not get image data")
            return
        }
        
        guard let image = UIImage(data: imageData) else {
            print("Error: Could not create image from data")
            return
        }
        
        // Create an image with overlays if needed
        let finalImage = addOverlaysToImage(image)
        
        // Save to photo library
        saveImageToPhotoLibrary(finalImage)
    }
    
    private func addOverlaysToImage(_ image: UIImage) -> UIImage {
        return PhotoCaptureProcessor.addOverlaysToImage(
            image,
            activeGuides: overlayView.getActiveGuides(),
            aspectRatio: overlayView.getCurrentAspectRatio(),
            focalLength: overlayView.getCurrentFocalLength(),
            currentDrill: overlayView.getCurrentDrill()
        )
    }
    
    private func saveImageToPhotoLibrary(_ image: UIImage) {
        PHPhotoLibrary.requestAuthorization { status in
            guard status == .authorized else {
                DispatchQueue.main.async {
                    self.showPhotoLibraryPermissionAlert()
                }
                return
            }
            
            UIImageWriteToSavedPhotosAlbum(image, self, #selector(self.image(_:didFinishSavingWithError:contextInfo:)), nil)
        }
    }
    
    @objc private func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        DispatchQueue.main.async {
            if let error = error {
                self.showAlert(title: "Save Error", message: "Failed to save photo: \(error.localizedDescription)")
            } else {
                self.showAlert(title: "Photo Saved", message: "Your composition practice photo has been saved to your photo library.")
            }
        }
    }
    
    private func showPhotoLibraryPermissionAlert() {
        let alert = UIAlertController(
            title: "Photo Library Access Required",
            message: "ComposeIQ needs photo library access to save your practice photos. Please enable photo library access in Settings.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(settingsUrl)
            }
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - DrillsViewControllerDelegate

protocol DrillsViewControllerDelegate: AnyObject {
    func didSelectDrill(_ drill: PracticeDrill)
    func didClearDrill()
}

extension ViewController: DrillsViewControllerDelegate {
    func didSelectDrill(_ drill: PracticeDrill) {
        DrillManager.shared.activateDrill(drill)
        overlayView.setDrill(drill)
    }
    
    func didClearDrill() {
        DrillManager.shared.deactivateCurrentDrill()
        overlayView.setDrill(nil)
    }
}

