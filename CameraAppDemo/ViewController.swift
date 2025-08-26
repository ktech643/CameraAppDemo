//
//  ViewController.swift
//  ComposeIQ
//
//  Created by Jahan on 8/26/25.
//

import UIKit
import AVFoundation
import Photos

class CameraViewController: UIViewController {
    
    // MARK: - Camera Properties
    private var captureSession: AVCaptureSession!
    private var backCamera: AVCaptureDevice!
    private var backInput: AVCaptureDeviceInput!
    private var previewLayer: AVCaptureVideoPreviewLayer!
    private var photoOutput: AVCapturePhotoOutput!
    
    // MARK: - UI Components
    private var cameraPreviewView: UIView!
    private var overlayView: CompositionOverlayView!
    private var aspectRatioMaskView: AspectRatioMaskView!
    private var bottomToolbar: UIView!
    private var sideToolbar: UIView!
    private var shutterButton: UIButton!
    
    // MARK: - Control Properties
    private var currentAspectRatio: AspectRatio = .fourByFive
    private var currentFocalLength: FocalLength = .mm50
    private var activeGuides: Set<CompositionGuide> = []
    private var currentDrill: PracticeDrill?
    
    // MARK: - Constants
    private struct Constants {
        static let tealColor = UIColor(red: 0.2, green: 0.7, blue: 0.6, alpha: 1.0)
        static let toolbarHeight: CGFloat = 80
        static let sideToolbarWidth: CGFloat = 60
        static let shutterButtonSize: CGFloat = 70
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCamera()
        requestCameraPermission()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if captureSession?.isRunning == false {
            DispatchQueue.global(qos: .background).async { [weak self] in
                self?.captureSession?.startRunning()
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if captureSession?.isRunning == true {
            DispatchQueue.global(qos: .background).async { [weak self] in
                self?.captureSession?.stopRunning()
            }
        }
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    // MARK: - Setup Methods
    
    private func setupUI() {
        view.backgroundColor = .black
        
        setupCameraPreviewView()
        setupOverlayView()
        setupAspectRatioMask()
        setupBottomToolbar()
        setupSideToolbar()
        setupShutterButton()
        setupConstraints()
    }
    
    private func setupCameraPreviewView() {
        cameraPreviewView = UIView()
        cameraPreviewView.translatesAutoresizingMaskIntoConstraints = false
        cameraPreviewView.backgroundColor = .black
        view.addSubview(cameraPreviewView)
    }
    
    private func setupOverlayView() {
        overlayView = CompositionOverlayView()
        overlayView.translatesAutoresizingMaskIntoConstraints = false
        overlayView.backgroundColor = .clear
        overlayView.isUserInteractionEnabled = false
        view.addSubview(overlayView)
    }
    
    private func setupAspectRatioMask() {
        aspectRatioMaskView = AspectRatioMaskView()
        aspectRatioMaskView.translatesAutoresizingMaskIntoConstraints = false
        aspectRatioMaskView.backgroundColor = .clear
        aspectRatioMaskView.isUserInteractionEnabled = false
        view.addSubview(aspectRatioMaskView)
    }
    
    private func setupBottomToolbar() {
        bottomToolbar = UIView()
        bottomToolbar.translatesAutoresizingMaskIntoConstraints = false
        bottomToolbar.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        view.addSubview(bottomToolbar)
        
        // Aspect ratio buttons
        let aspectRatios: [AspectRatio] = [.threeByTwo, .fourByFive, .oneByOne, .sixteenByNine]
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 20
        bottomToolbar.addSubview(stackView)
        
        for ratio in aspectRatios {
            let button = createAspectRatioButton(for: ratio)
            stackView.addArrangedSubview(button)
        }
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: bottomToolbar.centerXAnchor, constant: -40),
            stackView.centerYAnchor.constraint(equalTo: bottomToolbar.centerYAnchor),
            stackView.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    private func setupSideToolbar() {
        sideToolbar = UIView()
        sideToolbar.translatesAutoresizingMaskIntoConstraints = false
        sideToolbar.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        view.addSubview(sideToolbar)
        
        // Guide toggle buttons
        let guides: [CompositionGuide] = [.ruleOfThirds, .centerCross, .goldenRatio, .diagonals]
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.distribution = .fillEqually
        stackView.spacing = 15
        sideToolbar.addSubview(stackView)
        
        for guide in guides {
            let button = createGuideToggleButton(for: guide)
            stackView.addArrangedSubview(button)
        }
        
        // Focal length buttons
        let focalLengthStackView = UIStackView()
        focalLengthStackView.translatesAutoresizingMaskIntoConstraints = false
        focalLengthStackView.axis = .vertical
        focalLengthStackView.distribution = .fillEqually
        focalLengthStackView.spacing = 10
        sideToolbar.addSubview(focalLengthStackView)
        
        let focalLengths: [FocalLength] = [.mm24, .mm35, .mm50, .mm85]
        for focalLength in focalLengths {
            let button = createFocalLengthButton(for: focalLength)
            focalLengthStackView.addArrangedSubview(button)
        }
        
        // Drill button
        let drillButton = UIButton(type: .system)
        drillButton.translatesAutoresizingMaskIntoConstraints = false
        drillButton.setTitle("DRILL", for: .normal)
        drillButton.setTitleColor(.white, for: .normal)
        drillButton.titleLabel?.font = UIFont.systemFont(ofSize: 10, weight: .medium)
        drillButton.backgroundColor = Constants.tealColor
        drillButton.layer.cornerRadius = 8
        drillButton.addTarget(self, action: #selector(drillButtonTapped), for: .touchUpInside)
        sideToolbar.addSubview(drillButton)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: sideToolbar.topAnchor, constant: 20),
            stackView.centerXAnchor.constraint(equalTo: sideToolbar.centerXAnchor),
            stackView.widthAnchor.constraint(equalToConstant: 40),
            
            focalLengthStackView.topAnchor.constraint(equalTo: stackView.bottomAnchor, constant: 30),
            focalLengthStackView.centerXAnchor.constraint(equalTo: sideToolbar.centerXAnchor),
            focalLengthStackView.widthAnchor.constraint(equalToConstant: 40),
            
            drillButton.bottomAnchor.constraint(equalTo: sideToolbar.bottomAnchor, constant: -20),
            drillButton.centerXAnchor.constraint(equalTo: sideToolbar.centerXAnchor),
            drillButton.widthAnchor.constraint(equalToConstant: 50),
            drillButton.heightAnchor.constraint(equalToConstant: 30)
        ])
    }
    
    private func setupShutterButton() {
        shutterButton = UIButton(type: .custom)
        shutterButton.translatesAutoresizingMaskIntoConstraints = false
        shutterButton.backgroundColor = .white
        shutterButton.layer.cornerRadius = Constants.shutterButtonSize / 2
        shutterButton.layer.borderWidth = 3
        shutterButton.layer.borderColor = UIColor.white.cgColor
        shutterButton.addTarget(self, action: #selector(shutterButtonTapped), for: .touchUpInside)
        
        // Inner circle for shutter button effect
        let innerCircle = UIView()
        innerCircle.translatesAutoresizingMaskIntoConstraints = false
        innerCircle.backgroundColor = .white
        innerCircle.layer.cornerRadius = (Constants.shutterButtonSize - 12) / 2
        innerCircle.isUserInteractionEnabled = false
        shutterButton.addSubview(innerCircle)
        
        view.addSubview(shutterButton)
        
        NSLayoutConstraint.activate([
            innerCircle.centerXAnchor.constraint(equalTo: shutterButton.centerXAnchor),
            innerCircle.centerYAnchor.constraint(equalTo: shutterButton.centerYAnchor),
            innerCircle.widthAnchor.constraint(equalToConstant: Constants.shutterButtonSize - 12),
            innerCircle.heightAnchor.constraint(equalToConstant: Constants.shutterButtonSize - 12)
        ])
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Camera preview view
            cameraPreviewView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            cameraPreviewView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            cameraPreviewView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            cameraPreviewView.bottomAnchor.constraint(equalTo: bottomToolbar.topAnchor),
            
            // Overlay view
            overlayView.topAnchor.constraint(equalTo: cameraPreviewView.topAnchor),
            overlayView.leadingAnchor.constraint(equalTo: cameraPreviewView.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: cameraPreviewView.trailingAnchor),
            overlayView.bottomAnchor.constraint(equalTo: cameraPreviewView.bottomAnchor),
            
            // Aspect ratio mask
            aspectRatioMaskView.topAnchor.constraint(equalTo: cameraPreviewView.topAnchor),
            aspectRatioMaskView.leadingAnchor.constraint(equalTo: cameraPreviewView.leadingAnchor),
            aspectRatioMaskView.trailingAnchor.constraint(equalTo: cameraPreviewView.trailingAnchor),
            aspectRatioMaskView.bottomAnchor.constraint(equalTo: cameraPreviewView.bottomAnchor),
            
            // Bottom toolbar
            bottomToolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomToolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomToolbar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            bottomToolbar.heightAnchor.constraint(equalToConstant: Constants.toolbarHeight),
            
            // Side toolbar
            sideToolbar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            sideToolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            sideToolbar.bottomAnchor.constraint(equalTo: bottomToolbar.topAnchor),
            sideToolbar.widthAnchor.constraint(equalToConstant: Constants.sideToolbarWidth),
            
            // Shutter button
            shutterButton.centerXAnchor.constraint(equalTo: bottomToolbar.trailingAnchor, constant: -40),
            shutterButton.centerYAnchor.constraint(equalTo: bottomToolbar.centerYAnchor),
            shutterButton.widthAnchor.constraint(equalToConstant: Constants.shutterButtonSize),
            shutterButton.heightAnchor.constraint(equalToConstant: Constants.shutterButtonSize)
        ])
    }
    
    // MARK: - Camera Setup
    
    private func setupCamera() {
        captureSession = AVCaptureSession()
        captureSession.sessionPreset = .photo
        
        guard let backCamera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            print("Unable to access back camera!")
            return
        }
        
        self.backCamera = backCamera
        
        do {
            backInput = try AVCaptureDeviceInput(device: backCamera)
            
            if captureSession.canAddInput(backInput) {
                captureSession.addInput(backInput)
            }
            
            photoOutput = AVCapturePhotoOutput()
            
            if captureSession.canAddOutput(photoOutput) {
                captureSession.addOutput(photoOutput)
            }
            
            previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
            previewLayer.videoGravity = .resizeAspectFill
            cameraPreviewView.layer.addSublayer(previewLayer)
            
        } catch {
            print("Error setting up camera: \(error)")
        }
    }
    
    private func requestCameraPermission() {
        AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
            DispatchQueue.main.async {
                if granted {
                    self?.startCameraSession()
                } else {
                    self?.showCameraPermissionAlert()
                }
            }
        }
    }
    
    private func startCameraSession() {
        DispatchQueue.global(qos: .background).async { [weak self] in
            self?.captureSession?.startRunning()
        }
    }
    
    private func showCameraPermissionAlert() {
        let alert = UIAlertController(title: "Camera Access Required", 
                                    message: "ComposeIQ needs camera access to help you practice photography composition.", 
                                    preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(settingsURL)
            }
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = cameraPreviewView.bounds
        updateFocalLengthCrop()
    }
    
    // MARK: - Button Creation Methods
    
    private func createAspectRatioButton(for ratio: AspectRatio) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(ratio.displayName, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.setTitleColor(Constants.tealColor, for: .selected)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        button.tag = ratio.rawValue
        button.addTarget(self, action: #selector(aspectRatioButtonTapped(_:)), for: .touchUpInside)
        
        if ratio == currentAspectRatio {
            button.isSelected = true
        }
        
        return button
    }
    
    private func createGuideToggleButton(for guide: CompositionGuide) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(guide.shortName, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.setTitleColor(Constants.tealColor, for: .selected)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 10, weight: .medium)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        button.layer.cornerRadius = 8
        button.tag = guide.rawValue
        button.addTarget(self, action: #selector(guideToggleButtonTapped(_:)), for: .touchUpInside)
        
        return button
    }
    
    private func createFocalLengthButton(for focalLength: FocalLength) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(focalLength.displayName, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.setTitleColor(Constants.tealColor, for: .selected)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 10, weight: .medium)
        button.tag = focalLength.rawValue
        button.addTarget(self, action: #selector(focalLengthButtonTapped(_:)), for: .touchUpInside)
        
        if focalLength == currentFocalLength {
            button.isSelected = true
        }
        
        return button
    }
    
    // MARK: - Action Methods
    
    @objc private func aspectRatioButtonTapped(_ sender: UIButton) {
        // Update button states
        bottomToolbar.subviews.forEach { view in
            if let stackView = view as? UIStackView {
                stackView.arrangedSubviews.forEach { subview in
                    if let button = subview as? UIButton {
                        button.isSelected = (button.tag == sender.tag)
                    }
                }
            }
        }
        
        currentAspectRatio = AspectRatio(rawValue: sender.tag) ?? .fourByFive
        aspectRatioMaskView.aspectRatio = currentAspectRatio
        overlayView.aspectRatio = currentAspectRatio
        overlayView.setNeedsDisplay()
    }
    
    @objc private func guideToggleButtonTapped(_ sender: UIButton) {
        sender.isSelected.toggle()
        
        guard let guide = CompositionGuide(rawValue: sender.tag) else { return }
        
        if sender.isSelected {
            activeGuides.insert(guide)
        } else {
            activeGuides.remove(guide)
        }
        
        overlayView.activeGuides = activeGuides
        overlayView.setNeedsDisplay()
    }
    
    @objc private func focalLengthButtonTapped(_ sender: UIButton) {
        // Update button states
        sideToolbar.subviews.forEach { view in
            if let stackView = view as? UIStackView {
                stackView.arrangedSubviews.forEach { subview in
                    if let button = subview as? UIButton {
                        if FocalLength(rawValue: button.tag) != nil {
                            button.isSelected = (button.tag == sender.tag)
                        }
                    }
                }
            }
        }
        
        currentFocalLength = FocalLength(rawValue: sender.tag) ?? .mm50
        updateFocalLengthCrop()
    }
    
    @objc private func drillButtonTapped() {
        let drillVC = DrillSelectionViewController()
        drillVC.delegate = self
        present(drillVC, animated: true)
    }
    
    @objc private func shutterButtonTapped() {
        let settings = AVCapturePhotoSettings()
        settings.flashMode = .auto
        
        photoOutput.capturePhoto(with: settings, delegate: self)
        
        // Animate shutter button
        UIView.animate(withDuration: 0.1, animations: {
            self.shutterButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.shutterButton.transform = .identity
            }
        }
    }
    
    // MARK: - Focal Length Cropping
    
    private func updateFocalLengthCrop() {
        guard let previewLayer = previewLayer else { return }
        
        let cropFactor = currentFocalLength.cropFactor
        let frame = cameraPreviewView.bounds
        
        let cropWidth = frame.width / cropFactor
        let cropHeight = frame.height / cropFactor
        
        let x = (frame.width - cropWidth) / 2
        let y = (frame.height - cropHeight) / 2
        
        let cropRect = CGRect(x: x, y: y, width: cropWidth, height: cropHeight)
        
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        previewLayer.frame = cropRect
        CATransaction.commit()
    }
}

// MARK: - AVCapturePhotoCaptureDelegate

extension CameraViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else {
            print("Error capturing photo: \(error?.localizedDescription ?? "Unknown error")")
            return
        }
        
        // Create composite image with overlays if needed
        let finalImage = createCompositeImage(from: image)
        
        // Save to photo library
        PHPhotoLibrary.requestAuthorization { status in
            guard status == .authorized else { return }
            
            PHPhotoLibrary.shared().performChanges({
                PHAssetCreationRequest.creationRequestForAsset(from: finalImage)
            }) { success, error in
                DispatchQueue.main.async {
                    if success {
                        self.showPhotoSavedAlert()
                    } else {
                        print("Error saving photo: \(error?.localizedDescription ?? "Unknown error")")
                    }
                }
            }
        }
    }
    
    private func createCompositeImage(from image: UIImage) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: image.size)
        
        return renderer.image { context in
            // Draw original image
            image.draw(at: .zero)
            
            // Draw overlays if enabled
            if !activeGuides.isEmpty {
                let overlayRenderer = CompositionOverlayRenderer()
                overlayRenderer.drawOverlays(
                    in: CGRect(origin: .zero, size: image.size),
                    guides: activeGuides,
                    aspectRatio: currentAspectRatio,
                    context: context.cgContext
                )
            }
        }
    }
    
    private func showPhotoSavedAlert() {
        let alert = UIAlertController(title: "Photo Saved", message: "Your practice photo has been saved to your photo library.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - DrillSelectionDelegate

extension CameraViewController: DrillSelectionDelegate {
    func didSelectDrill(_ drill: PracticeDrill) {
        currentDrill = drill
        
        // Show drill instruction overlay
        let instructionView = DrillInstructionView(drill: drill)
        instructionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(instructionView)
        
        NSLayoutConstraint.activate([
            instructionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            instructionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            instructionView.trailingAnchor.constraint(equalTo: sideToolbar.leadingAnchor, constant: -20),
            instructionView.heightAnchor.constraint(equalToConstant: 100)
        ])
        
        // Auto-hide after 5 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            UIView.animate(withDuration: 0.3) {
                instructionView.alpha = 0
            } completion: { _ in
                instructionView.removeFromSuperview()
            }
        }
    }
}

