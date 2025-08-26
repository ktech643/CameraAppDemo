//
//  CameraViewController.swift
//  ComposeIQ
//
//  Created by ComposeIQ Team
//

import UIKit
import AVFoundation

class CameraViewController: UIViewController {
    
    // MARK: - Properties
    
    private let cameraService = CameraService()
    
    // Camera preview
    private var previewView: UIView!
    private var previewLayer: AVCaptureVideoPreviewLayer!
    
    // Overlay views
    private var overlayView: CompositionOverlayView!
    private var aspectRatioMaskView: AspectRatioMaskView!
    
    // UI Elements
    private var shutterButton: UIButton!
    private var aspectRatioButton: UIButton!
    private var focalLengthButton: UIButton!
    private var guideButton: UIButton!
    private var drillsButton: UIButton!
    private var flipCameraButton: UIButton!
    private var overlayToggleButton: UIButton!
    
    // Drill instruction view
    private var drillInstructionView: DrillInstructionView!
    
    // Current settings
    private var currentGuide: CompositionGuide = .ruleOfThirds
    private var currentAspectRatio: AspectRatio = .threeByTwo
    private var currentFocalLength: FocalLength = .thirtyFive
    private var currentDrill: PracticeDrill?
    private var overlaysVisible = true
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupCamera()
        
        // Request camera permission
        cameraService.requestCameraAuthorization { [weak self] granted in
            if granted {
                self?.cameraService.startSession()
            } else {
                self?.showPermissionAlert()
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if cameraService.isAuthorized {
            cameraService.startSession()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        cameraService.stopSession()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // Update preview layer frame
        previewLayer?.frame = previewView.bounds
        
        // Update overlay frames
        overlayView?.frame = previewView.bounds
        aspectRatioMaskView?.frame = previewView.bounds
        
        // Update aspect ratio mask
        updateAspectRatioMask()
    }
    
    override var prefersStatusBarHidden: Bool {
        return true
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .black
        
        // Preview view
        previewView = UIView()
        previewView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(previewView)
        
        // Overlay view
        overlayView = CompositionOverlayView()
        overlayView.translatesAutoresizingMaskIntoConstraints = false
        overlayView.isUserInteractionEnabled = false
        overlayView.currentGuide = currentGuide
        view.addSubview(overlayView)
        
        // Aspect ratio mask view
        aspectRatioMaskView = AspectRatioMaskView()
        aspectRatioMaskView.translatesAutoresizingMaskIntoConstraints = false
        aspectRatioMaskView.isUserInteractionEnabled = false
        aspectRatioMaskView.currentAspectRatio = currentAspectRatio
        view.addSubview(aspectRatioMaskView)
        
        // Create bottom toolbar
        createBottomToolbar()
        
        // Create side toolbar
        createSideToolbar()
        
        // Create drill instruction view
        drillInstructionView = DrillInstructionView()
        drillInstructionView.translatesAutoresizingMaskIntoConstraints = false
        drillInstructionView.isHidden = true
        drillInstructionView.delegate = self
        view.addSubview(drillInstructionView)
        
        // Setup constraints
        setupConstraints()
    }
    
    private func createBottomToolbar() {
        let toolbar = UIView()
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        toolbar.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        view.addSubview(toolbar)
        
        // Shutter button
        shutterButton = UIButton(type: .custom)
        shutterButton.translatesAutoresizingMaskIntoConstraints = false
        shutterButton.backgroundColor = .white
        shutterButton.layer.cornerRadius = 35
        shutterButton.layer.borderWidth = 4
        shutterButton.layer.borderColor = UIColor.white.cgColor
        shutterButton.addTarget(self, action: #selector(shutterButtonTapped), for: .touchUpInside)
        toolbar.addSubview(shutterButton)
        
        // Aspect ratio button
        aspectRatioButton = createToolbarButton(systemName: "rectangle", action: #selector(aspectRatioButtonTapped))
        toolbar.addSubview(aspectRatioButton)
        
        // Focal length button
        focalLengthButton = createToolbarButton(title: currentFocalLength.displayName, action: #selector(focalLengthButtonTapped))
        toolbar.addSubview(focalLengthButton)
        
        // Constraints
        NSLayoutConstraint.activate([
            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbar.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            toolbar.heightAnchor.constraint(equalToConstant: 120),
            
            shutterButton.centerXAnchor.constraint(equalTo: toolbar.centerXAnchor),
            shutterButton.centerYAnchor.constraint(equalTo: toolbar.centerYAnchor, constant: -10),
            shutterButton.widthAnchor.constraint(equalToConstant: 70),
            shutterButton.heightAnchor.constraint(equalToConstant: 70),
            
            aspectRatioButton.leadingAnchor.constraint(equalTo: toolbar.leadingAnchor, constant: 40),
            aspectRatioButton.centerYAnchor.constraint(equalTo: shutterButton.centerYAnchor),
            aspectRatioButton.widthAnchor.constraint(equalToConstant: 50),
            aspectRatioButton.heightAnchor.constraint(equalToConstant: 50),
            
            focalLengthButton.trailingAnchor.constraint(equalTo: toolbar.trailingAnchor, constant: -40),
            focalLengthButton.centerYAnchor.constraint(equalTo: shutterButton.centerYAnchor),
            focalLengthButton.widthAnchor.constraint(equalToConstant: 50),
            focalLengthButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func createSideToolbar() {
        let toolbar = UIView()
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        toolbar.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        toolbar.layer.cornerRadius = 25
        view.addSubview(toolbar)
        
        // Guide button
        guideButton = createToolbarButton(systemName: currentGuide.icon, action: #selector(guideButtonTapped))
        toolbar.addSubview(guideButton)
        
        // Drills button
        drillsButton = createToolbarButton(systemName: "graduationcap", action: #selector(drillsButtonTapped))
        toolbar.addSubview(drillsButton)
        
        // Flip camera button
        flipCameraButton = createToolbarButton(systemName: "camera.rotate", action: #selector(flipCameraButtonTapped))
        toolbar.addSubview(flipCameraButton)
        
        // Overlay toggle button
        overlayToggleButton = createToolbarButton(systemName: "eye", action: #selector(overlayToggleButtonTapped))
        toolbar.addSubview(overlayToggleButton)
        
        // Constraints
        NSLayoutConstraint.activate([
            toolbar.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            toolbar.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            toolbar.widthAnchor.constraint(equalToConstant: 50),
            toolbar.heightAnchor.constraint(equalToConstant: 260),
            
            guideButton.centerXAnchor.constraint(equalTo: toolbar.centerXAnchor),
            guideButton.topAnchor.constraint(equalTo: toolbar.topAnchor, constant: 20),
            guideButton.widthAnchor.constraint(equalToConstant: 40),
            guideButton.heightAnchor.constraint(equalToConstant: 40),
            
            drillsButton.centerXAnchor.constraint(equalTo: toolbar.centerXAnchor),
            drillsButton.topAnchor.constraint(equalTo: guideButton.bottomAnchor, constant: 20),
            drillsButton.widthAnchor.constraint(equalToConstant: 40),
            drillsButton.heightAnchor.constraint(equalToConstant: 40),
            
            flipCameraButton.centerXAnchor.constraint(equalTo: toolbar.centerXAnchor),
            flipCameraButton.topAnchor.constraint(equalTo: drillsButton.bottomAnchor, constant: 20),
            flipCameraButton.widthAnchor.constraint(equalToConstant: 40),
            flipCameraButton.heightAnchor.constraint(equalToConstant: 40),
            
            overlayToggleButton.centerXAnchor.constraint(equalTo: toolbar.centerXAnchor),
            overlayToggleButton.topAnchor.constraint(equalTo: flipCameraButton.bottomAnchor, constant: 20),
            overlayToggleButton.widthAnchor.constraint(equalToConstant: 40),
            overlayToggleButton.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            previewView.topAnchor.constraint(equalTo: view.topAnchor),
            previewView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            previewView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            previewView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            overlayView.topAnchor.constraint(equalTo: previewView.topAnchor),
            overlayView.leadingAnchor.constraint(equalTo: previewView.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: previewView.trailingAnchor),
            overlayView.bottomAnchor.constraint(equalTo: previewView.bottomAnchor),
            
            aspectRatioMaskView.topAnchor.constraint(equalTo: previewView.topAnchor),
            aspectRatioMaskView.leadingAnchor.constraint(equalTo: previewView.leadingAnchor),
            aspectRatioMaskView.trailingAnchor.constraint(equalTo: previewView.trailingAnchor),
            aspectRatioMaskView.bottomAnchor.constraint(equalTo: previewView.bottomAnchor),
            
            drillInstructionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            drillInstructionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            drillInstructionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -80),
            drillInstructionView.heightAnchor.constraint(lessThanOrEqualToConstant: 200)
        ])
    }
    
    private func setupCamera() {
        cameraService.delegate = self
        
        // Add preview layer
        previewLayer = cameraService.previewLayer
        previewView.layer.addSublayer(previewLayer)
    }
    
    private func createToolbarButton(systemName: String? = nil, title: String? = nil, action: Selector) -> UIButton {
        let button = UIButton(type: .custom)
        button.translatesAutoresizingMaskIntoConstraints = false
        
        if let systemName = systemName {
            let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .medium)
            button.setImage(UIImage(systemName: systemName, withConfiguration: config), for: .normal)
        } else if let title = title {
            button.setTitle(title, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        }
        
        button.tintColor = .white
        button.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        button.layer.cornerRadius = 20
        button.addTarget(self, action: action, for: .touchUpInside)
        
        return button
    }
    
    // MARK: - Actions
    
    @objc private func shutterButtonTapped() {
        // Animate shutter button
        UIView.animate(withDuration: 0.1, animations: {
            self.shutterButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.shutterButton.transform = .identity
            }
        }
        
        // Capture photo
        let overlayImage = overlaysVisible ? captureOverlayImage() : nil
        
        cameraService.capturePhoto(includeOverlay: overlaysVisible, overlayImage: overlayImage) { [weak self] result in
            switch result {
            case .success:
                self?.showPhotoSavedAlert()
            case .failure(let error):
                self?.showErrorAlert(error)
            }
        }
    }
    
    @objc private func aspectRatioButtonTapped() {
        let actionSheet = UIAlertController(title: "Select Aspect Ratio", message: nil, preferredStyle: .actionSheet)
        
        for ratio in AspectRatio.allCases {
            let action = UIAlertAction(title: ratio.rawValue, style: .default) { [weak self] _ in
                self?.currentAspectRatio = ratio
                self?.updateAspectRatioMask()
                self?.aspectRatioButton.setImage(UIImage(systemName: ratio.icon), for: .normal)
            }
            
            if ratio == currentAspectRatio {
                action.setValue(true, forKey: "checked")
            }
            
            actionSheet.addAction(action)
        }
        
        actionSheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        if let popover = actionSheet.popoverPresentationController {
            popover.sourceView = aspectRatioButton
            popover.sourceRect = aspectRatioButton.bounds
        }
        
        present(actionSheet, animated: true)
    }
    
    @objc private func focalLengthButtonTapped() {
        let actionSheet = UIAlertController(title: "Select Focal Length", message: nil, preferredStyle: .actionSheet)
        
        for focal in FocalLength.allCases {
            let action = UIAlertAction(title: focal.displayName, style: .default) { [weak self] _ in
                self?.currentFocalLength = focal
                self?.cameraService.setFocalLength(focal)
                self?.focalLengthButton.setTitle(focal.displayName, for: .normal)
            }
            
            if focal == currentFocalLength {
                action.setValue(true, forKey: "checked")
            }
            
            actionSheet.addAction(action)
        }
        
        actionSheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        if let popover = actionSheet.popoverPresentationController {
            popover.sourceView = focalLengthButton
            popover.sourceRect = focalLengthButton.bounds
        }
        
        present(actionSheet, animated: true)
    }
    
    @objc private func guideButtonTapped() {
        let actionSheet = UIAlertController(title: "Select Composition Guide", message: nil, preferredStyle: .actionSheet)
        
        for guide in CompositionGuide.allCases {
            let action = UIAlertAction(title: guide.rawValue, style: .default) { [weak self] _ in
                self?.currentGuide = guide
                self?.overlayView.currentGuide = guide
                self?.guideButton.setImage(UIImage(systemName: guide.icon), for: .normal)
            }
            
            if guide == currentGuide {
                action.setValue(true, forKey: "checked")
            }
            
            actionSheet.addAction(action)
        }
        
        actionSheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        if let popover = actionSheet.popoverPresentationController {
            popover.sourceView = guideButton
            popover.sourceRect = guideButton.bounds
        }
        
        present(actionSheet, animated: true)
    }
    
    @objc private func drillsButtonTapped() {
        let drillsVC = DrillsListViewController()
        drillsVC.delegate = self
        let nav = UINavigationController(rootViewController: drillsVC)
        nav.modalPresentationStyle = .pageSheet
        
        if let sheet = nav.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }
        
        present(nav, animated: true)
    }
    
    @objc private func flipCameraButtonTapped() {
        cameraService.switchCamera()
        
        // Animate button
        UIView.animate(withDuration: 0.3) {
            self.flipCameraButton.transform = CGAffineTransform(rotationAngle: .pi)
        } completion: { _ in
            self.flipCameraButton.transform = .identity
        }
    }
    
    @objc private func overlayToggleButtonTapped() {
        overlaysVisible.toggle()
        
        overlayView.isHidden = !overlaysVisible
        overlayToggleButton.setImage(UIImage(systemName: overlaysVisible ? "eye" : "eye.slash"), for: .normal)
        
        // Animate visibility change
        UIView.animate(withDuration: 0.2) {
            self.overlayView.alpha = self.overlaysVisible ? 1.0 : 0.0
        }
    }
    
    // MARK: - Helper Methods
    
    private func updateAspectRatioMask() {
        aspectRatioMaskView.currentAspectRatio = currentAspectRatio
        
        // Update overlay view to match aspect ratio
        let previewFrame = currentAspectRatio.calculatePreviewFrame(for: previewView.bounds.size)
        overlayView.activeFrame = previewFrame
    }
    
    private func captureOverlayImage() -> UIImage? {
        let renderer = UIGraphicsImageRenderer(bounds: previewView.bounds)
        
        return renderer.image { context in
            // Draw overlay
            overlayView.layer.render(in: context.cgContext)
            
            // Draw aspect ratio mask
            aspectRatioMaskView.layer.render(in: context.cgContext)
        }
    }
    
    private func showPermissionAlert() {
        let alert = UIAlertController(
            title: "Camera Access Required",
            message: "Please enable camera access in Settings to use ComposeIQ.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Open Settings", style: .default) { _ in
            if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(settingsURL)
            }
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func showPhotoSavedAlert() {
        let alert = UIAlertController(
            title: "Photo Saved",
            message: "Your photo has been saved to the photo library.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        
        present(alert, animated: true)
    }
    
    private func showErrorAlert(_ error: Error) {
        let alert = UIAlertController(
            title: "Error",
            message: error.localizedDescription,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        
        present(alert, animated: true)
    }
}

// MARK: - CameraServiceDelegate

extension CameraViewController: CameraServiceDelegate {
    func cameraService(_ service: CameraService, didOutput sampleBuffer: CMSampleBuffer) {
        // Handle sample buffer if needed for future features
    }
    
    func cameraService(_ service: CameraService, didEncounterError error: Error) {
        DispatchQueue.main.async {
            self.showErrorAlert(error)
        }
    }
    
    func cameraServiceDidChangeAuthorizationStatus(_ service: CameraService) {
        if service.isAuthorized {
            service.startSession()
        }
    }
}

// MARK: - DrillsListViewControllerDelegate

extension CameraViewController: DrillsListViewControllerDelegate {
    func drillsListViewController(_ controller: DrillsListViewController, didSelectDrill drill: PracticeDrill) {
        currentDrill = drill
        
        // Update guide to suggested guide
        currentGuide = drill.suggestedGuide
        overlayView.currentGuide = currentGuide
        guideButton.setImage(UIImage(systemName: currentGuide.icon), for: .normal)
        
        // Show drill instructions
        drillInstructionView.drill = drill
        drillInstructionView.isHidden = false
        
        // Animate instruction view appearance
        drillInstructionView.alpha = 0
        UIView.animate(withDuration: 0.3) {
            self.drillInstructionView.alpha = 1.0
        }
        
        // Dismiss drills list
        controller.dismiss(animated: true)
    }
}

// MARK: - DrillInstructionViewDelegate

extension CameraViewController: DrillInstructionViewDelegate {
    func drillInstructionViewDidDismiss(_ view: DrillInstructionView) {
        currentDrill = nil
        
        UIView.animate(withDuration: 0.3, animations: {
            view.alpha = 0
        }) { _ in
            view.isHidden = true
        }
    }
}