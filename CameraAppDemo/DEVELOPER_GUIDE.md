# ComposeIQ Developer Guide

This guide provides detailed technical information for developers working on ComposeIQ.

## Project Architecture

### 📐 Design Patterns

ComposeIQ follows several key design patterns:

1. **MVC (Model-View-Controller)**
   - Models: `CompositionGuide`, `AspectRatio`, `FocalLength`, `PracticeDrill`
   - Views: `CameraOverlayView`, `DrillsViewController`
   - Controllers: `ViewController` (main camera controller)

2. **Singleton Pattern**
   - `DrillManager.shared` for global drill state management

3. **Delegate Pattern**
   - `DrillsViewControllerDelegate` for drill selection communication
   - `AVCapturePhotoCaptureDelegate` for photo capture handling

4. **Strategy Pattern**
   - Different rendering strategies for each composition guide type

### 🏗️ Core Components Deep Dive

#### CameraOverlayView
**Purpose:** Handles all visual overlays on the camera preview

**Key Methods:**
```swift
func toggleGuide(_ guide: CompositionGuideType)        // Enable/disable guides
func setAspectRatio(_ aspectRatio: AspectRatioType)    // Change aspect ratio
func setFocalLength(_ focalLength: FocalLengthType)    // Change focal length simulation
func setDrill(_ drill: PracticeDrill?)                 // Activate/deactivate drill
```

**Rendering Pipeline:**
1. `draw(_:)` called when view needs redraw
2. Calculate visible frame based on aspect ratio and focal length
3. Draw aspect ratio masks (letterbox effect)
4. Draw active composition guides
5. Draw focal length indicators

#### CompositionGuideRenderer
**Purpose:** Static methods for rendering composition guides

**Adding New Guides:**
```swift
// 1. Add to enum
enum CompositionGuideType: String, CaseIterable {
    case myGuide = "My Guide"
}

// 2. Add drawing method
private static func drawMyGuide(in rect: CGRect, context: CGContext) {
    context.saveGState()
    context.setStrokeColor(UIColor.white.cgColor)
    context.setLineWidth(1.0)
    context.setAlpha(0.7)
    
    // Your drawing code here
    
    context.restoreGState()
}

// 3. Add to switch statement in drawGuide()
case .myGuide:
    drawMyGuide(in: rect, context: context)
```

#### DrillManager
**Purpose:** Centralized management of practice drills

**Key Features:**
- Singleton pattern ensures consistent state
- Filters drills by difficulty level
- Tracks active drill state
- Thread-safe drill activation/deactivation

### 📱 Camera Integration

#### AVFoundation Setup
```swift
// Session configuration
captureSession = AVCaptureSession()
captureSession.sessionPreset = .photo

// Input device
let backCamera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
let input = try AVCaptureDeviceInput(device: backCamera)

// Output for photos
photoOutput = AVCapturePhotoOutput()

// Preview layer
previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
previewLayer.videoGravity = .resizeAspectFill
```

#### Performance Considerations
- Camera session runs on background queue
- Preview layer updates on main queue
- Overlay rendering optimized with Core Graphics
- Memory management for photo capture

### 🎨 UI Architecture

#### Layout Strategy
- **Auto Layout** for responsive design
- **Stack Views** for guide button organization
- **Constraint-based** responsive layouts
- **Safe Area** compliance for all devices

#### Color Scheme
```swift
// Primary colors
let tealAccent = UIColor.systemTeal          // #30B0C7
let backgroundColor = UIColor.black
let foregroundColor = UIColor.white

// Overlay colors
let overlayColor = UIColor.white.withAlphaComponent(0.7)
let maskColor = UIColor.black.withAlphaComponent(0.5)
```

#### Animation Framework
```swift
// Button press feedback
func animatePress(completion: (() -> Void)? = nil)

// Active state pulse
func addPulseAnimation()
func removePulseAnimation()

// Flash effect for photo capture
// Implemented inline in capturePhoto()
```

## Advanced Features

### 🔍 Focal Length Simulation

The focal length simulation works by cropping the camera view to simulate different fields of view:

```swift
// Zoom factors (relative to 50mm baseline)
case .mm24: return 0.6   // Shows more (wide angle)
case .mm35: return 0.8   // Moderate wide
case .mm50: return 1.0   // Normal (baseline)
case .mm85: return 1.4   // More zoomed (telephoto)
```

**Implementation Details:**
- Uses crop rectangles rather than digital zoom
- Maintains image quality
- Visual indicators show crop boundaries
- Combines with aspect ratio calculations

### 📐 Aspect Ratio System

Dynamic aspect ratio calculation with letterbox masking:

```swift
// Calculate visible area
func calculateVisibleFrame(for aspectRatio: AspectRatioType, in containerFrame: CGRect) -> CGRect

// Generate mask paths for dimmed areas
func calculateMaskPaths(for aspectRatio: AspectRatioType, in containerFrame: CGRect) -> [UIBezierPath]
```

**Features:**
- Maintains proper proportions on all devices
- Smooth transitions between ratios
- Visual masking of cropped areas
- Integration with focal length simulation

### 🎓 Drill System

Comprehensive practice drill framework:

```swift
// Drill structure
struct PracticeDrill {
    let type: PracticeDrillType
    let isActive: Bool
    
    var title: String
    var instruction: String
    var suggestedGuides: [CompositionGuideType]
    var difficulty: DrillDifficulty
}
```

**Difficulty Levels:**
- **Beginner:** Basic composition rules
- **Intermediate:** Complex multi-element compositions
- **Advanced:** Artistic and creative techniques

### 📸 Photo Processing

Advanced photo capture with overlay rendering:

```swift
// Process captured image with overlays
static func addOverlaysToImage(_ image: UIImage, 
                               activeGuides: Set<CompositionGuideType>,
                               aspectRatio: AspectRatioType,
                               focalLength: FocalLengthType,
                               currentDrill: PracticeDrill?) -> UIImage
```

**Features:**
- Preserves original image quality
- Renders overlays at photo resolution
- Includes drill information
- Proper aspect ratio and focal length application

## Testing Strategy

### 🧪 Unit Testing

**Recommended Test Coverage:**

1. **Model Tests:**
   ```swift
   func testAspectRatioCalculations()
   func testFocalLengthCropping()
   func testDrillManagerState()
   ```

2. **Overlay Tests:**
   ```swift
   func testGuideRendering()
   func testOverlayFrameCalculations()
   func testMaskGeneration()
   ```

3. **Camera Tests:**
   ```swift
   func testCameraPermissions()
   func testPhotoCapture()
   func testSessionManagement()
   ```

### 📱 Device Testing

**Required Testing Matrix:**
- iPhone SE (smallest screen)
- iPhone 14 (standard size)
- iPhone 14 Plus/Pro Max (largest screen)
- iPad (if supporting tablet)

**Test Scenarios:**
- Camera permission flows
- Photo library permission flows
- Aspect ratio changes
- Guide toggle functionality
- Drill selection and activation
- Photo capture and save

### 🔧 Performance Testing

**Key Metrics:**
- Camera preview frame rate (target: 30fps)
- Overlay rendering performance
- Memory usage during photo capture
- Battery impact during extended use

## Debugging Tips

### 🐛 Common Issues

**Camera Preview Not Showing:**
```swift
// Check session running state
print("Session running: \(captureSession.isRunning)")

// Verify input device
print("Camera device: \(cameraDevice?.localizedName ?? "None")")

// Check preview layer setup
print("Preview layer frame: \(previewLayer.frame)")
```

**Overlays Not Visible:**
```swift
// Debug overlay view hierarchy
print("Overlay view frame: \(overlayView.frame)")
print("Overlay view superview: \(overlayView.superview)")

// Check active guides
print("Active guides: \(overlayView.getActiveGuides())")
```

**Photo Capture Issues:**
```swift
// Monitor photo output delegate
func photoOutput(_ output: AVCapturePhotoOutput, willCapturePhotoFor resolvedSettings: AVCaptureResolvedPhotoSettings) {
    print("Photo capture starting...")
}

func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
    print("Photo capture completed with error: \(error?.localizedDescription ?? "None")")
}
```

### 🔍 Debugging Tools

**Console Logging:**
```swift
// Enable detailed camera debugging
#if DEBUG
private let cameraDebugEnabled = true
#else
private let cameraDebugEnabled = false
#endif
```

**Visual Debugging:**
```swift
// Show overlay bounds for debugging
overlayView.layer.borderColor = UIColor.red.cgColor
overlayView.layer.borderWidth = 2.0

// Highlight guide rendering areas
context.setStrokeColor(UIColor.red.cgColor)
context.stroke(debugRect)
```

## Performance Optimization

### 🚀 Best Practices

1. **Camera Performance:**
   - Run capture session on background queue
   - Minimize main thread camera operations
   - Proper session lifecycle management

2. **Overlay Rendering:**
   - Use Core Graphics for optimal performance
   - Cache expensive calculations
   - Minimize overdraw in complex guides

3. **Memory Management:**
   - Weak delegate references
   - Proper capture session cleanup
   - Efficient image processing

4. **Battery Optimization:**
   - Pause session when app backgrounded
   - Optimize capture settings
   - Minimize continuous processing

### 📊 Profiling

**Key Areas to Profile:**
- CPU usage during overlay rendering
- Memory usage during photo capture
- GPU usage for preview layer
- Battery drain during extended use

**Recommended Tools:**
- Instruments Camera
- Instruments Core Animation
- Instruments Energy Log
- Instruments Allocations

## Deployment

### 📦 Build Configuration

**Release Settings:**
```swift
// Optimization flags
SWIFT_OPTIMIZATION_LEVEL = -O
GCC_OPTIMIZATION_LEVEL = fast
SWIFT_COMPILATION_MODE = wholemodule
```

**Info.plist Requirements:**
```xml
<key>NSCameraUsageDescription</key>
<string>ComposeIQ needs camera access to help you practice photography composition techniques with live preview and guides.</string>

<key>NSPhotoLibraryAddUsageDescription</key>
<string>ComposeIQ needs photo library access to save your practice photos with composition guides.</string>
```

### 🎯 TestFlight Distribution

**Preparation Checklist:**
- [ ] Update version numbers
- [ ] Test on multiple devices
- [ ] Verify camera permissions
- [ ] Test photo saving functionality
- [ ] Performance validation
- [ ] Memory leak testing

**Beta Testing Focus:**
- User interface usability
- Feature completeness
- Performance on older devices
- Battery life impact
- Crash stability

---

This developer guide provides the technical foundation for working with ComposeIQ. For additional support, refer to the main README.md or consult the inline code documentation.