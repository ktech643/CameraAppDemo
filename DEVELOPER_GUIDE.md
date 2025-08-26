# ComposeIQ Developer Guide

## Project Overview

ComposeIQ is a comprehensive iOS photography training app built with Swift and UIKit. It provides real-time composition guides, aspect ratio training, focal length simulation, and guided practice drills to help photographers improve their skills.

## Getting Started

### Prerequisites
- Xcode 15.0 or later
- iOS 17.0+ deployment target
- Apple Developer account (for device testing and App Store)
- Physical iOS device with camera

### Installation
1. Clone the repository or download the project files
2. Open `CameraAppDemo.xcodeproj` in Xcode
3. Select your Apple Developer team in the project settings
4. Connect an iOS device (camera functionality requires physical device)
5. Build and run the project

## Architecture Overview

### Design Pattern: MVC + Delegate
- **Model**: `PracticeDrill`, `AspectRatio`, `FocalLength`, `GuideType`
- **View**: `CompositionGuidesView`, `AspectRatioMaskView`, `DrillInstructionView`
- **Controller**: `ViewController` (main camera interface)
- **Manager**: `CameraManager` (handles AVFoundation operations)

### Key Components

#### ViewController.swift
Main camera interface that coordinates all features:
- Camera preview display
- UI toolbar management
- User interaction handling
- Camera manager integration

#### CameraManager.swift
AVFoundation wrapper for camera operations:
- Camera session management
- Photo capture functionality
- Focal length simulation via zoom
- Permission handling
- Delegate pattern for communication

#### CompositionGuides.swift
Custom drawing system for overlay guides:
- `CompositionGuidesView`: Draws all guide types
- `AspectRatioMaskView`: Creates letterbox effects
- Optimized for real-time rendering

#### PracticeDrills.swift
Practice drill system:
- `PracticeDrillsManager`: Manages drill library
- `DrillInstructionView`: Interactive instruction overlay
- Categorized and difficulty-based organization

## Core Features Implementation

### 1. Camera Live View
```swift
// AVCaptureVideoPreviewLayer for live camera feed
private func setupCamera() {
    let previewLayer = AVCaptureVideoPreviewLayer(session: cameraManager.captureSession)
    previewLayer.videoGravity = .resizeAspectFill
    cameraPreviewView.layer.insertSublayer(previewLayer, at: 0)
}
```

### 2. Composition Guides
```swift
// Custom drawing in CompositionGuidesView
override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext() else { return }
    
    for guide in activeGuides {
        switch guide {
        case .ruleOfThirds:
            drawRuleOfThirds(in: rect, context: context)
        // ... other guides
        }
    }
}
```

### 3. Aspect Ratio Masking
```swift
// AspectRatioMaskView creates letterbox effect
private func calculateActiveRect(viewRect: CGRect, targetRatio: CGFloat) -> CGRect {
    let viewAspectRatio = viewRect.width / viewRect.height
    
    if viewAspectRatio > targetRatio {
        // Mask left and right
        let activeWidth = viewRect.height * targetRatio
        let offset = (viewRect.width - activeWidth) / 2
        return CGRect(x: offset, y: 0, width: activeWidth, height: viewRect.height)
    } else {
        // Mask top and bottom
        let activeHeight = viewRect.width / targetRatio
        let offset = (viewRect.height - activeHeight) / 2
        return CGRect(x: 0, y: offset, width: viewRect.width, height: activeHeight)
    }
}
```

### 4. Focal Length Simulation
```swift
// Digital zoom to simulate different focal lengths
private func applyFocalLengthConfiguration() {
    guard let device = videoDeviceInput?.device else { return }
    
    try device.lockForConfiguration()
    let zoomFactor = currentFocalLength.zoomFactor
    if zoomFactor <= device.activeFormat.videoMaxZoomFactor {
        device.videoZoomFactor = zoomFactor
    }
    device.unlockForConfiguration()
}
```

### 5. Practice Drills
```swift
// Drill library with categorization
struct PracticeDrill {
    let id: String
    let title: String
    let instruction: String
    let recommendedGuides: [GuideType]
    let category: DrillCategory
    let difficulty: DrillDifficulty
}
```

## User Interface Design

### Layout Structure
```
┌─────────────────────────────────────┐
│ Top Toolbar (Focal Length | Practice)│
├─────────────────────────────────────┤
│                                     │
│         Camera Preview              │ Side Toolbar
│       with Guide Overlays           │ (Guide Buttons)
│       and Aspect Masking            │
│                                     │
├─────────────────────────────────────┤
│ Bottom Toolbar (Aspect | Shutter)   │
└─────────────────────────────────────┘
```

### Color Scheme
- Primary: Black/White for minimal distraction
- Accent: Teal (#007AFF) for active controls
- Secondary: Orange for practice features
- Guide Lines: Semi-transparent white (0.7 alpha)

### Typography
- System fonts for consistency
- Bold fonts for button labels
- Regular fonts for instructions

## Testing Strategy

### Unit Testing Areas
- Composition guide calculations
- Aspect ratio math
- Focal length zoom factors
- Drill categorization logic

### Integration Testing
- Camera manager delegate methods
- UI state management
- Photo saving workflow
- Permission handling

### Device Testing Checklist
- [ ] Camera preview works on all supported devices
- [ ] Composition guides render correctly
- [ ] Aspect ratio masking accurate on different screen sizes
- [ ] Photo capture and saving functional
- [ ] Performance smooth during real-time use
- [ ] Memory usage reasonable
- [ ] Battery impact minimal

## Performance Optimization

### Camera Performance
```swift
// Background queue for camera operations
private let sessionQueue = DispatchQueue(label: "camera.session.queue")

// Efficient video output settings
videoDataOutput.videoSettings = [
    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
]
```

### Drawing Performance
```swift
// Optimized guide drawing
override func draw(_ rect: CGRect) {
    // Use Core Graphics for efficient line drawing
    // Minimize context state changes
    // Batch stroke operations
}
```

### Memory Management
```swift
// Weak delegate references
weak var delegate: CameraManagerDelegate?

// Proper view lifecycle management
override func viewDidDisappear(_ animated: Bool) {
    super.viewDidDisappear(animated)
    cameraManager.stopSession() // Stop camera when not needed
}
```

## Security and Privacy

### Camera Permissions
```xml
<!-- Info.plist -->
<key>NSCameraUsageDescription</key>
<string>ComposeIQ needs access to your camera to provide live composition guides and help you practice photography techniques.</string>
```

### Photo Library Access
```xml
<key>NSPhotoLibraryAddUsageDescription</key>
<string>ComposeIQ needs access to save your practice photos to your photo library.</string>
```

### Best Practices
- Request permissions only when needed
- Provide clear explanations for permission usage
- Handle permission denial gracefully
- No data collection or tracking

## App Store Guidelines Compliance

### Design Guidelines
- Follows iOS Human Interface Guidelines
- Native iOS controls and patterns
- Consistent with system appearance
- Accessibility support included

### Technical Requirements
- Built with latest Xcode and iOS SDK
- Supports current iOS version
- Optimized for all device sizes
- No private API usage

### Content Guidelines
- Educational content only
- No inappropriate material
- Clear app description and screenshots
- Accurate feature representation

## Troubleshooting

### Common Development Issues

**Build Errors**:
- Verify all Swift files are included in target
- Check for missing imports
- Ensure proper delegate conformance

**Runtime Crashes**:
- Check camera permissions
- Verify device capabilities
- Handle nil cases for optional values

**UI Issues**:
- Test on multiple device sizes
- Verify Auto Layout constraints
- Check view hierarchy setup

**Camera Issues**:
- Must test on physical device
- Check camera session configuration
- Verify video device input setup

### Debug Tools
- Xcode debugger and console
- Instruments for performance profiling
- Device logs for crash analysis
- Network link conditioner for testing

## Future Enhancements

### Potential Features
- More composition guide types (fibonacci, dynamic symmetry)
- Video recording with guides
- Social sharing capabilities
- Progress tracking and achievements
- Custom drill creation
- Apple Watch companion app

### Technical Improvements
- SwiftUI migration for modern UI
- Core ML for automatic composition analysis
- ARKit integration for 3D composition
- Cloud sync for user progress
- Accessibility improvements

## Deployment

### TestFlight Distribution
1. Archive build in Xcode
2. Upload to App Store Connect
3. Add internal/external testers
4. Gather feedback and iterate

### App Store Submission
1. Prepare app metadata
2. Create screenshots and preview videos
3. Submit for review
4. Respond to Apple feedback
5. Release to App Store

### Maintenance
- Monitor crash reports
- Update for new iOS versions
- Add new features based on feedback
- Maintain compatibility with new devices

## Support and Documentation

### User Support
- In-app help and tutorials
- FAQ documentation
- Email support channel
- App Store review responses

### Developer Resources
- Code documentation
- Architecture diagrams
- API reference
- Contribution guidelines

---

**Note**: This is a foundational implementation. Production apps should include comprehensive error handling, analytics, user onboarding, and extensive testing across all supported devices.