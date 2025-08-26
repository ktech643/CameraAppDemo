//
//  ViewController.swift
//  ComposeIQ
//
//  Main camera view controller with composition guides and practice features
//

import UIKit
import AVFoundation
import Photos

class ViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let cameraPreviewView = UIView()
    private var previewLayer: AVCaptureVideoPreviewLayer?
    
    private let compositionGuidesView = CompositionGuidesView()
    private let aspectRatioMaskView = AspectRatioMaskView()
    
    // Bottom toolbar
    private let bottomToolbar = UIView()
    private let shutterButton = UIButton(type: .custom)
    private let aspectRatioButton = UIButton(type: .system)
    
    // Side toolbar
    private let sideToolbar = UIStackView()
    private let guideButtons: [UIButton] = GuideType.allCases.map { _ in
        let button = UIButton(type: .system)
        button.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        button.layer.cornerRadius = 25
        button.tintColor = .white
        return button
    }
    
    // Top toolbar
    private let topToolbar = UIView()
    private let focalLengthButton = UIButton(type: .system)
    private let drillButton = UIButton(type: .system)
    
    // MARK: - Properties
    
    private let cameraManager = CameraManager()
    private var currentAspectRatio: AspectRatio = .ratio3_2 {
        didSet {
            aspectRatioMaskView.aspectRatio = currentAspectRatio
            updateAspectRatioButton()
        }
    }
    
    private var currentFocalLength: FocalLength = .mm50 {
        didSet {
            cameraManager.currentFocalLength = currentFocalLength
            updateFocalLengthButton()
        }
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCamera()
        requestPermissions()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        cameraManager.startSession()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        cameraManager.stopSession()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = cameraPreviewView.bounds
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .black
        
        setupCameraPreview()
        setupCompositionGuides()
        setupToolbars()
        setupConstraints()
    }
    
    private func setupCameraPreview() {
        cameraPreviewView.backgroundColor = .black
        view.addSubview(cameraPreviewView)
        
        // Add overlay views
        cameraPreviewView.addSubview(aspectRatioMaskView)
        cameraPreviewView.addSubview(compositionGuidesView)
    }
    
    private func setupCompositionGuides() {
        compositionGuidesView.backgroundColor = .clear
        aspectRatioMaskView.backgroundColor = .clear
    }
    
    private func setupToolbars() {
        setupBottomToolbar()
        setupSideToolbar()
        setupTopToolbar()
    }
    
    private func setupBottomToolbar() {
        bottomToolbar.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        view.addSubview(bottomToolbar)
        
        // Shutter button
        shutterButton.setImage(UIImage(systemName: "camera.circle"), for: .normal)
        shutterButton.tintColor = .white
        shutterButton.contentHorizontalAlignment = .fill
        shutterButton.contentVerticalAlignment = .fill
        shutterButton.addTarget(self, action: #selector(shutterButtonTapped), for: .touchUpInside)
        bottomToolbar.addSubview(shutterButton)
        
        // Aspect ratio button
        aspectRatioButton.setTitle(currentAspectRatio.displayName, for: .normal)
        aspectRatioButton.setTitleColor(.white, for: .normal)
        aspectRatioButton.backgroundColor = UIColor.systemTeal
        aspectRatioButton.layer.cornerRadius = 8
        aspectRatioButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        aspectRatioButton.addTarget(self, action: #selector(aspectRatioButtonTapped), for: .touchUpInside)
        bottomToolbar.addSubview(aspectRatioButton)
    }
    
    private func setupSideToolbar() {
        sideToolbar.axis = .vertical
        sideToolbar.spacing = 12
        sideToolbar.alignment = .center
        view.addSubview(sideToolbar)
        
        // Guide buttons
        for (index, guideType) in GuideType.allCases.enumerated() {
            let button = guideButtons[index]
            let iconName = iconName(for: guideType)
            button.setImage(UIImage(systemName: iconName), for: .normal)
            button.tag = index
            button.addTarget(self, action: #selector(guideButtonTapped(_:)), for: .touchUpInside)
            sideToolbar.addArrangedSubview(button)
        }
    }
    
    private func setupTopToolbar() {
        topToolbar.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        view.addSubview(topToolbar)
        
        // Focal length button
        focalLengthButton.setTitle(currentFocalLength.displayName, for: .normal)
        focalLengthButton.setTitleColor(.white, for: .normal)
        focalLengthButton.backgroundColor = UIColor.systemTeal
        focalLengthButton.layer.cornerRadius = 8
        focalLengthButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        focalLengthButton.addTarget(self, action: #selector(focalLengthButtonTapped), for: .touchUpInside)
        topToolbar.addSubview(focalLengthButton)
        
        // Drill button
        drillButton.setTitle("Practice", for: .normal)
        drillButton.setTitleColor(.white, for: .normal)
        drillButton.backgroundColor = UIColor.systemOrange
        drillButton.layer.cornerRadius = 8
        drillButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        drillButton.addTarget(self, action: #selector(drillButtonTapped), for: .touchUpInside)
        topToolbar.addSubview(drillButton)
    }
    
    private func setupConstraints() {
        // Disable autoresizing masks
        [cameraPreviewView, aspectRatioMaskView, compositionGuidesView, bottomToolbar, sideToolbar, topToolbar, shutterButton, aspectRatioButton, focalLengthButton, drillButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        guideButtons.forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        
        NSLayoutConstraint.activate([
            // Camera preview (full screen)
            cameraPreviewView.topAnchor.constraint(equalTo: view.topAnchor),
            cameraPreviewView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            cameraPreviewView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            cameraPreviewView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Aspect ratio mask (same as camera preview)
            aspectRatioMaskView.topAnchor.constraint(equalTo: cameraPreviewView.topAnchor),
            aspectRatioMaskView.leadingAnchor.constraint(equalTo: cameraPreviewView.leadingAnchor),
            aspectRatioMaskView.trailingAnchor.constraint(equalTo: cameraPreviewView.trailingAnchor),
            aspectRatioMaskView.bottomAnchor.constraint(equalTo: cameraPreviewView.bottomAnchor),
            
            // Composition guides (same as camera preview)
            compositionGuidesView.topAnchor.constraint(equalTo: cameraPreviewView.topAnchor),
            compositionGuidesView.leadingAnchor.constraint(equalTo: cameraPreviewView.leadingAnchor),
            compositionGuidesView.trailingAnchor.constraint(equalTo: cameraPreviewView.trailingAnchor),
            compositionGuidesView.bottomAnchor.constraint(equalTo: cameraPreviewView.bottomAnchor),
            
            // Bottom toolbar
            bottomToolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomToolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomToolbar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            bottomToolbar.heightAnchor.constraint(equalToConstant: 100),
            
            // Shutter button
            shutterButton.centerXAnchor.constraint(equalTo: bottomToolbar.centerXAnchor),
            shutterButton.centerYAnchor.constraint(equalTo: bottomToolbar.centerYAnchor),
            shutterButton.widthAnchor.constraint(equalToConstant: 70),
            shutterButton.heightAnchor.constraint(equalToConstant: 70),
            
            // Aspect ratio button
            aspectRatioButton.trailingAnchor.constraint(equalTo: bottomToolbar.trailingAnchor, constant: -20),
            aspectRatioButton.centerYAnchor.constraint(equalTo: bottomToolbar.centerYAnchor),
            aspectRatioButton.widthAnchor.constraint(equalToConstant: 60),
            aspectRatioButton.heightAnchor.constraint(equalToConstant: 40),
            
            // Side toolbar
            sideToolbar.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            sideToolbar.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Top toolbar
            topToolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topToolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topToolbar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            topToolbar.heightAnchor.constraint(equalToConstant: 60),
            
            // Focal length button
            focalLengthButton.leadingAnchor.constraint(equalTo: topToolbar.leadingAnchor, constant: 20),
            focalLengthButton.centerYAnchor.constraint(equalTo: topToolbar.centerYAnchor),
            focalLengthButton.widthAnchor.constraint(equalToConstant: 60),
            focalLengthButton.heightAnchor.constraint(equalToConstant: 40),
            
            // Drill button
            drillButton.trailingAnchor.constraint(equalTo: topToolbar.trailingAnchor, constant: -20),
            drillButton.centerYAnchor.constraint(equalTo: topToolbar.centerYAnchor),
            drillButton.widthAnchor.constraint(equalToConstant: 80),
            drillButton.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        // Guide button constraints
        guideButtons.forEach { button in
            NSLayoutConstraint.activate([
                button.widthAnchor.constraint(equalToConstant: 50),
                button.heightAnchor.constraint(equalToConstant: 50)
            ])
        }
    }
    
    private func setupCamera() {
        cameraManager.delegate = self
        
        // Setup preview layer
        let previewLayer = AVCaptureVideoPreviewLayer(session: cameraManager.captureSession)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = cameraPreviewView.bounds
        cameraPreviewView.layer.insertSublayer(previewLayer, at: 0)
        self.previewLayer = previewLayer
    }
    
    private func requestPermissions() {
        cameraManager.requestCameraPermission { [weak self] granted in
            if !granted {
                self?.showPermissionAlert()
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func iconName(for guideType: GuideType) -> String {
        switch guideType {
        case .ruleOfThirds:
            return "grid"
        case .centerCross:
            return "plus"
        case .goldenRatio:
            return "fibonacci"
        case .diagonals:
            return "diagonal.arrow"
        }
    }
    
    private func updateAspectRatioButton() {
        aspectRatioButton.setTitle(currentAspectRatio.displayName, for: .normal)
    }
    
    private func updateFocalLengthButton() {
        focalLengthButton.setTitle(currentFocalLength.displayName, for: .normal)
    }
    
    private func updateGuideButton(_ button: UIButton, isActive: Bool) {
        button.backgroundColor = isActive ? UIColor.systemTeal : UIColor.black.withAlphaComponent(0.6)
    }
    
    private func showPermissionAlert() {
        let alert = UIAlertController(
            title: "Camera Permission Required",
            message: "ComposeIQ needs camera access to provide composition guides. Please grant permission in Settings.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(settingsURL)
            }
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    // MARK: - Action Methods
    
    @objc private func shutterButtonTapped() {
        // Add haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // Animate shutter button
        UIView.animate(withDuration: 0.1, animations: {
            self.shutterButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.shutterButton.transform = .identity
            }
        }
        
        cameraManager.capturePhoto()
    }
    
    @objc private func aspectRatioButtonTapped() {
        showAspectRatioSelection()
    }
    
    @objc private func focalLengthButtonTapped() {
        showFocalLengthSelection()
    }
    
    @objc private func drillButtonTapped() {
        showRandomDrill()
    }
    
    @objc private func guideButtonTapped(_ sender: UIButton) {
        guard sender.tag < GuideType.allCases.count else { return }
        
        let guideType = GuideType.allCases[sender.tag]
        compositionGuidesView.toggleGuide(guideType)
        
        let isActive = compositionGuidesView.isGuideActive(guideType)
        updateGuideButton(sender, isActive: isActive)
        
        // Haptic feedback
        let feedbackGenerator = UIImpactFeedbackGenerator(style: .light)
        feedbackGenerator.impactOccurred()
    }
    
    // MARK: - Selection Methods
    
    private func showAspectRatioSelection() {
        let alert = UIAlertController(title: "Select Aspect Ratio", message: nil, preferredStyle: .actionSheet)
        
        for aspectRatio in AspectRatio.allCases {
            let action = UIAlertAction(title: aspectRatio.displayName, style: .default) { [weak self] _ in
                self?.currentAspectRatio = aspectRatio
            }
            
            if aspectRatio == currentAspectRatio {
                action.setValue(true, forKey: "checked")
            }
            
            alert.addAction(action)
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // For iPad
        if let popover = alert.popoverPresentationController {
            popover.sourceView = aspectRatioButton
            popover.sourceRect = aspectRatioButton.bounds
        }
        
        present(alert, animated: true)
    }
    
    private func showFocalLengthSelection() {
        let alert = UIAlertController(title: "Select Focal Length", message: nil, preferredStyle: .actionSheet)
        
        for focalLength in FocalLength.allCases {
            let action = UIAlertAction(title: focalLength.displayName, style: .default) { [weak self] _ in
                self?.currentFocalLength = focalLength
            }
            
            if focalLength == currentFocalLength {
                action.setValue(true, forKey: "checked")
            }
            
            alert.addAction(action)
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // For iPad
        if let popover = alert.popoverPresentationController {
            popover.sourceView = focalLengthButton
            popover.sourceRect = focalLengthButton.bounds
        }
        
        present(alert, animated: true)
    }
    
    private func showRandomDrill() {
        guard let drill = PracticeDrillsManager.shared.getRandomDrill() else { return }
        
        let instructionView = DrillInstructionView(frame: view.bounds)
        instructionView.onClose = { [weak self] in
            // Optionally enable recommended guides
            for guide in drill.recommendedGuides {
                self?.compositionGuidesView.setGuideActive(guide, active: true)
                
                // Update button state
                if let index = GuideType.allCases.firstIndex(of: guide) {
                    self?.updateGuideButton(self?.guideButtons[index] ?? UIButton(), isActive: true)
                }
            }
        }
        
        view.addSubview(instructionView)
        instructionView.showDrill(drill)
    }
    
    private func savePhotoToLibrary(_ imageData: Data) {
        PHPhotoLibrary.requestAuthorization { status in
            guard status == .authorized else { return }
            
            PHPhotoLibrary.shared().performChanges({
                let creationRequest = PHAssetCreationRequest.forAsset()
                creationRequest.addResource(with: .photo, data: imageData, options: nil)
            }) { [weak self] success, error in
                DispatchQueue.main.async {
                    if success {
                        self?.showSaveSuccessMessage()
                    } else {
                        self?.showSaveErrorMessage(error)
                    }
                }
            }
        }
    }
    
    private func showSaveSuccessMessage() {
        let alert = UIAlertController(title: "Photo Saved", message: "Your photo has been saved to the photo library.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showSaveErrorMessage(_ error: Error?) {
        let alert = UIAlertController(title: "Save Failed", message: error?.localizedDescription ?? "Failed to save photo", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - CameraManagerDelegate

extension ViewController: CameraManagerDelegate {
    func cameraManager(_ manager: CameraManager, didOutput sampleBuffer: CMSampleBuffer) {
        // Handle live preview updates if needed
    }
    
    func cameraManager(_ manager: CameraManager, didCapturePhoto imageData: Data) {
        savePhotoToLibrary(imageData)
    }
    
    func cameraManager(_ manager: CameraManager, didFailWithError error: Error) {
        DispatchQueue.main.async { [weak self] in
            let alert = UIAlertController(title: "Camera Error", message: error.localizedDescription, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self?.present(alert, animated: true)
        }
    }
}