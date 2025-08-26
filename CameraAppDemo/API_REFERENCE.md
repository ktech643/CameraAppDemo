# ComposeIQ API Reference

Complete API documentation for all classes, methods, and protocols in ComposeIQ.

## Table of Contents

- [Core Classes](#core-classes)
- [Enumerations](#enumerations)
- [Protocols](#protocols)
- [Extensions](#extensions)
- [Utilities](#utilities)

---

## Core Classes

### ViewController
Main camera view controller implementing all ComposeIQ features.

#### Properties
```swift
private var captureSession: AVCaptureSession!
private var previewLayer: AVCaptureVideoPreviewLayer!
private var photoOutput: AVCapturePhotoOutput!
private var cameraDevice: AVCaptureDevice?
private let overlayView: CameraOverlayView
```

#### Key Methods
```swift
// Lifecycle
override func viewDidLoad()
override func viewWillAppear(_ animated: Bool)
override func viewWillDisappear(_ animated: Bool)

// Camera setup
private func checkCameraPermissions()
private func setupCamera()
private func setupPreviewLayer()

// Actions
@objc private func capturePhoto()
@objc private func guideButtonTapped(_ sender: UIButton)
@objc private func aspectRatioButtonTapped()
@objc private func focalLengthButtonTapped()
@objc private func drillButtonTapped()
```

### CameraOverlayView
Handles all visual overlays on the camera preview.

#### Properties
```swift
private var activeGuides: Set<CompositionGuideType>
private var currentAspectRatio: AspectRatioType
private var currentFocalLength: FocalLengthType
private var currentDrill: PracticeDrill?
```

#### Public Methods
```swift
func toggleGuide(_ guide: CompositionGuideType)
func setAspectRatio(_ aspectRatio: AspectRatioType)
func setFocalLength(_ focalLength: FocalLengthType)
func setDrill(_ drill: PracticeDrill?)
func isGuideActive(_ guide: CompositionGuideType) -> Bool

// Getters
func getCurrentAspectRatio() -> AspectRatioType
func getCurrentFocalLength() -> FocalLengthType
func getActiveGuides() -> Set<CompositionGuideType>
func getCurrentDrill() -> PracticeDrill?
```

### DrillsViewController
Drill selection and management interface.

#### Properties
```swift
weak var delegate: DrillsViewControllerDelegate?
private let drillManager: DrillManager
private let tableView: UITableView
```

#### Key Methods
```swift
override func viewDidLoad()
@objc private func closeButtonTapped()
@objc private func clearDrillTapped()
```

### DrillManager
Singleton for managing practice drills.

#### Properties
```swift
static let shared: DrillManager
private var availableDrills: [PracticeDrill]
private var currentDrill: PracticeDrill?
```

#### Public Methods
```swift
func getAllDrills() -> [PracticeDrill]
func getDrillsByDifficulty(_ difficulty: DrillDifficulty) -> [PracticeDrill]
func activateDrill(_ drill: PracticeDrill)
func deactivateCurrentDrill()
func getCurrentDrill() -> PracticeDrill?
func getRandomDrill() -> PracticeDrill
```

---

## Enumerations

### CompositionGuideType
Defines available composition guide types.

```swift
enum CompositionGuideType: String, CaseIterable {
    case ruleOfThirds = "Rule of Thirds"
    case centerCross = "Center Cross"
    case goldenRatio = "Golden Ratio"
    case diagonals = "Diagonals"
    
    var iconName: String { get }
}
```

### AspectRatioType
Defines supported aspect ratios.

```swift
enum AspectRatioType: String, CaseIterable {
    case threeTwo = "3:2"
    case fourFive = "4:5"
    case oneOne = "1:1"
    case sixteenNine = "16:9"
    
    var ratio: CGFloat { get }
    var displayName: String { get }
}
```

### FocalLengthType
Defines simulated focal lengths.

```swift
enum FocalLengthType: String, CaseIterable {
    case mm24 = "24mm"
    case mm35 = "35mm"
    case mm50 = "50mm"
    case mm85 = "85mm"
    
    var zoomFactor: CGFloat { get }
    var displayName: String { get }
    var description: String { get }
}
```

### PracticeDrillType
Defines available practice drills.

```swift
enum PracticeDrillType: String, CaseIterable {
    case ruleOfThirdsSubject = "rule_of_thirds_subject"
    case leadingLines = "leading_lines"
    case symmetry = "symmetry"
    case framingElements = "framing_elements"
    case foregroundBackground = "foreground_background"
    case patterns = "patterns"
    case negativespace = "negative_space"
    case colorHarmony = "color_harmony"
    
    var title: String { get }
    var instruction: String { get }
    var suggestedGuides: [CompositionGuideType] { get }
    var difficulty: DrillDifficulty { get }
}
```

### DrillDifficulty
Defines drill difficulty levels.

```swift
enum DrillDifficulty: String, CaseIterable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    
    var color: UIColor { get }
}
```

---

## Protocols

### DrillsViewControllerDelegate
Handles communication between drill selection and main camera view.

```swift
protocol DrillsViewControllerDelegate: AnyObject {
    func didSelectDrill(_ drill: PracticeDrill)
    func didClearDrill()
}
```

---

## Structures

### PracticeDrill
Represents a practice drill instance.

```swift
struct PracticeDrill {
    let type: PracticeDrillType
    let isActive: Bool
    
    var title: String { get }
    var instruction: String { get }
    var suggestedGuides: [CompositionGuideType] { get }
    var difficulty: DrillDifficulty { get }
    
    init(type: PracticeDrillType, isActive: Bool = false)
}
```

---

## Utility Classes

### CompositionGuideRenderer
Static methods for rendering composition guides.

#### Static Methods
```swift
static func drawGuide(_ guide: CompositionGuideType, in rect: CGRect, context: CGContext)

// Private rendering methods
private static func drawRuleOfThirds(in rect: CGRect, context: CGContext)
private static func drawCenterCross(in rect: CGRect, context: CGContext)
private static func drawGoldenRatio(in rect: CGRect, context: CGContext)
private static func drawDiagonals(in rect: CGRect, context: CGContext)
```

### AspectRatioCalculator
Utility methods for aspect ratio calculations.

#### Static Methods
```swift
static func calculateVisibleFrame(for aspectRatio: AspectRatioType, in containerFrame: CGRect) -> CGRect
static func calculateMaskPaths(for aspectRatio: AspectRatioType, in containerFrame: CGRect) -> [UIBezierPath]
```

### FocalLengthCalculator
Utility methods for focal length simulation.

#### Static Methods
```swift
static func calculateCropRect(for focalLength: FocalLengthType, in bounds: CGRect) -> CGRect
static func configurePreviewLayer(_ previewLayer: AVCaptureVideoPreviewLayer, for focalLength: FocalLengthType)
static func calculateTransform(for focalLength: FocalLengthType) -> CGAffineTransform
```

### PhotoCaptureProcessor
Handles photo processing with overlay rendering.

#### Static Methods
```swift
static func addOverlaysToImage(_ image: UIImage, 
                               activeGuides: Set<CompositionGuideType>,
                               aspectRatio: AspectRatioType,
                               focalLength: FocalLengthType,
                               currentDrill: PracticeDrill?) -> UIImage
```

---

## Extensions

### UIView + Animation
Enhanced visual feedback animations.

```swift
extension UIView {
    func animatePress(completion: (() -> Void)? = nil)
    func addPulseAnimation()
    func removePulseAnimation()
}
```

### ViewController + AVCapturePhotoCaptureDelegate
Photo capture handling.

```swift
extension ViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?)
    
    private func addOverlaysToImage(_ image: UIImage) -> UIImage
    private func saveImageToPhotoLibrary(_ image: UIImage)
    @objc private func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer)
}
```

### ViewController + DrillsViewControllerDelegate
Drill management delegation.

```swift
extension ViewController: DrillsViewControllerDelegate {
    func didSelectDrill(_ drill: PracticeDrill)
    func didClearDrill()
}
```

---

## Custom UI Components

### DrillTableViewCell
Custom table view cell for drill display.

#### Properties
```swift
private let titleLabel: UILabel
private let descriptionLabel: UILabel
private let difficultyBadge: UIView
private let difficultyLabel: UILabel
```

#### Methods
```swift
func configure(with drill: PracticeDrill)
func configureAsActionButton(title: String, color: UIColor)
```

---

## Usage Examples

### Basic Guide Toggle
```swift
// Toggle rule of thirds guide
overlayView.toggleGuide(.ruleOfThirds)

// Check if guide is active
let isActive = overlayView.isGuideActive(.ruleOfThirds)
```

### Aspect Ratio Change
```swift
// Set 1:1 square aspect ratio
overlayView.setAspectRatio(.oneOne)

// Get current aspect ratio
let currentRatio = overlayView.getCurrentAspectRatio()
```

### Drill Management
```swift
// Get all beginner drills
let beginnerDrills = DrillManager.shared.getDrillsByDifficulty(.beginner)

// Activate a specific drill
DrillManager.shared.activateDrill(drill)
overlayView.setDrill(drill)

// Clear active drill
DrillManager.shared.deactivateCurrentDrill()
overlayView.setDrill(nil)
```

### Photo Capture with Overlays
```swift
// Capture photo (handled by delegate)
let settings = AVCapturePhotoSettings()
photoOutput.capturePhoto(with: settings, delegate: self)

// Process captured image with overlays
let processedImage = PhotoCaptureProcessor.addOverlaysToImage(
    originalImage,
    activeGuides: overlayView.getActiveGuides(),
    aspectRatio: overlayView.getCurrentAspectRatio(),
    focalLength: overlayView.getCurrentFocalLength(),
    currentDrill: overlayView.getCurrentDrill()
)
```

---

## Error Handling

### Camera Permissions
```swift
// Check camera authorization status
let status = AVCaptureDevice.authorizationStatus(for: .video)

switch status {
case .authorized:
    // Setup camera
case .notDetermined:
    // Request permission
case .denied, .restricted:
    // Show permission alert
}
```

### Photo Library Permissions
```swift
PHPhotoLibrary.requestAuthorization { status in
    guard status == .authorized else {
        // Handle permission denied
        return
    }
    // Save photo
}
```

### Camera Setup Errors
```swift
do {
    let input = try AVCaptureDeviceInput(device: camera)
    // Configure session
} catch {
    print("Camera setup error: \(error)")
    // Handle error appropriately
}
```

---

## Performance Considerations

### Memory Management
- Use weak references for delegates
- Properly clean up capture sessions
- Manage photo processing memory usage

### Rendering Optimization
- Minimize overlay redrawing
- Use efficient Core Graphics operations
- Cache expensive calculations

### Battery Optimization
- Pause camera session when backgrounded
- Optimize capture settings for efficiency
- Minimize continuous processing operations

---

This API reference provides comprehensive documentation for all public interfaces in ComposeIQ. For implementation examples and architectural guidance, refer to the Developer Guide.