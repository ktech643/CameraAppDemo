//
//  CameraOverlayView.swift
//  ComposeIQ
//
//  Handles all overlay rendering including composition guides, aspect ratio masks, and drill instructions
//

import UIKit

// MARK: - Camera Overlay View

class CameraOverlayView: UIView {
    
    // MARK: - Properties
    
    private var activeGuides: Set<CompositionGuideType> = []
    private var currentAspectRatio: AspectRatioType = .threeTwo
    private var currentFocalLength: FocalLengthType = .mm50
    private var currentDrill: PracticeDrill?
    
    private let instructionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white
        label.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.layer.cornerRadius = 8
        label.clipsToBounds = true
        label.isHidden = true
        return label
    }()
    
    private let focalLengthLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        label.textColor = .white
        label.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        label.textAlignment = .center
        label.layer.cornerRadius = 4
        label.clipsToBounds = true
        return label
    }()
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        backgroundColor = .clear
        isOpaque = false
        
        addSubview(instructionLabel)
        addSubview(focalLengthLabel)
        
        setupConstraints()
        updateFocalLengthDisplay()
    }
    
    private func setupConstraints() {
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        focalLengthLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // Instruction label at the top
            instructionLabel.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 20),
            instructionLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            instructionLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            
            // Focal length label at the top right
            focalLengthLabel.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 10),
            focalLengthLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            focalLengthLabel.widthAnchor.constraint(equalToConstant: 60),
            focalLengthLabel.heightAnchor.constraint(equalToConstant: 24)
        ])
    }
    
    // MARK: - Draw Method
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        // Calculate the visible area based on aspect ratio and focal length
        let visibleFrame = calculateVisibleFrame()
        
        // Draw aspect ratio masks (darken areas outside the aspect ratio)
        drawAspectRatioMasks(in: rect, visibleFrame: visibleFrame, context: context)
        
        // Draw composition guides within the visible frame
        drawCompositionGuides(in: visibleFrame, context: context)
        
        // Draw focal length crop indicator
        drawFocalLengthIndicator(in: rect, visibleFrame: visibleFrame, context: context)
    }
    
    // MARK: - Configuration Methods
    
    func toggleGuide(_ guide: CompositionGuideType) {
        if activeGuides.contains(guide) {
            activeGuides.remove(guide)
        } else {
            activeGuides.insert(guide)
        }
        setNeedsDisplay()
    }
    
    func setAspectRatio(_ aspectRatio: AspectRatioType) {
        currentAspectRatio = aspectRatio
        setNeedsDisplay()
    }
    
    func setFocalLength(_ focalLength: FocalLengthType) {
        currentFocalLength = focalLength
        updateFocalLengthDisplay()
        setNeedsDisplay()
    }
    
    func setDrill(_ drill: PracticeDrill?) {
        currentDrill = drill
        updateInstructionDisplay()
        
        // Auto-enable suggested guides for the drill
        if let drill = drill {
            activeGuides.removeAll()
            for guide in drill.suggestedGuides {
                activeGuides.insert(guide)
            }
            setNeedsDisplay()
        }
    }
    
    func isGuideActive(_ guide: CompositionGuideType) -> Bool {
        return activeGuides.contains(guide)
    }
    
    // MARK: - Private Helper Methods
    
    private func calculateVisibleFrame() -> CGRect {
        // Start with aspect ratio calculation
        let aspectRatioFrame = AspectRatioCalculator.calculateVisibleFrame(for: currentAspectRatio, in: bounds)
        
        // Apply focal length cropping within the aspect ratio frame
        let focalLengthCrop = FocalLengthCalculator.calculateCropRect(for: currentFocalLength, in: aspectRatioFrame)
        
        return CGRect(
            x: aspectRatioFrame.origin.x + (focalLengthCrop.origin.x * aspectRatioFrame.width),
            y: aspectRatioFrame.origin.y + (focalLengthCrop.origin.y * aspectRatioFrame.height),
            width: focalLengthCrop.width * aspectRatioFrame.width,
            height: focalLengthCrop.height * aspectRatioFrame.height
        )
    }
    
    private func drawAspectRatioMasks(in rect: CGRect, visibleFrame: CGRect, context: CGContext) {
        context.saveGState()
        
        // Set mask color (semi-transparent black)
        context.setFillColor(UIColor.black.withAlphaComponent(0.5).cgColor)
        
        // Draw masks for areas outside the visible frame
        let maskPaths = AspectRatioCalculator.calculateMaskPaths(for: currentAspectRatio, in: rect)
        
        for path in maskPaths {
            context.addPath(path.cgPath)
            context.fillPath()
        }
        
        context.restoreGState()
    }
    
    private func drawCompositionGuides(in frame: CGRect, context: CGContext) {
        for guide in activeGuides {
            CompositionGuideRenderer.drawGuide(guide, in: frame, context: context)
        }
    }
    
    private func drawFocalLengthIndicator(in rect: CGRect, visibleFrame: CGRect, context: CGContext) {
        // Draw a subtle border around the focal length crop area
        if currentFocalLength != .mm50 { // Only show when not at "normal" focal length
            context.saveGState()
            context.setStrokeColor(UIColor.systemTeal.withAlphaComponent(0.3).cgColor)
            context.setLineWidth(2.0)
            context.stroke(visibleFrame)
            context.restoreGState()
        }
    }
    
    private func updateInstructionDisplay() {
        if let drill = currentDrill {
            instructionLabel.text = "  \(drill.title)\n\(drill.instruction)  "
            instructionLabel.isHidden = false
        } else {
            instructionLabel.isHidden = true
        }
    }
    
    private func updateFocalLengthDisplay() {
        focalLengthLabel.text = currentFocalLength.displayName
    }
    
    // MARK: - Public Getters
    
    func getCurrentAspectRatio() -> AspectRatioType {
        return currentAspectRatio
    }
    
    func getCurrentFocalLength() -> FocalLengthType {
        return currentFocalLength
    }
    
    func getActiveGuides() -> Set<CompositionGuideType> {
        return activeGuides
    }
    
    func getCurrentDrill() -> PracticeDrill? {
        return currentDrill
    }
}