# ComposeIQ - Photography Composition Training App

ComposeIQ is an iOS mobile app designed to help photographers practice and improve their composition skills through interactive camera overlays, aspect ratio simulation, focal length simulation, and guided practice drills.

## Features

### Core Features
- **Camera Live View with Overlays**: Real-time camera preview with composition guide overlays
- **Composition Guides**: Rule of Thirds, Center Cross, Golden Ratio Spiral, and Diagonal guides
- **Aspect Ratio Simulation**: Practice with 3:2, 4:5, 1:1, and 16:9 aspect ratios with letterbox masking
- **Focal Length Simulation**: Experience 24mm, 35mm, 50mm, and 85mm field-of-view feels through intelligent cropping
- **Practice Drills**: Guided composition exercises with 15+ built-in drills across multiple categories
- **Photo Capture**: Save practice photos with or without overlays to photo library

### User Interface
- **Clean, Minimal Design**: Black/white theme with teal accent color
- **Bottom Toolbar**: Aspect ratio selection and shutter button
- **Side Toolbar**: Composition guide toggles, focal length selection, and drill access
- **Responsive Layout**: Optimized for iPhone in portrait orientation

## Project Structure

```
CameraAppDemo/
├── ViewController.swift → CameraViewController.swift    # Main camera interface
├── Models.swift                                         # Data models and enums
├── CompositionOverlayView.swift                        # Overlay rendering system
├── AspectRatioMaskView.swift                           # Aspect ratio masking
├── DrillSelectionViewController.swift                  # Drill selection interface
├── DrillInstructionView.swift                          # Drill instruction overlays
├── Assets.xcassets/                                    # App icons and colors
├── Base.lproj/
│   ├── Main.storyboard                                 # Main storyboard
│   └── LaunchScreen.storyboard                         # Launch screen
├── Info.plist                                          # App configuration and permissions
└── README.md                                           # This documentation
```

## Architecture Overview

### Model Layer
- **AspectRatio**: Enum defining supported aspect ratios with display names and ratios
- **FocalLength**: Enum with crop factors to simulate different focal lengths
- **CompositionGuide**: Enum for overlay types with drawing specifications
- **PracticeDrill**: Struct containing drill information with built-in library

### View Layer
- **CameraViewController**: Main interface coordinating camera, overlays, and UI
- **CompositionOverlayView**: Custom UIView that draws composition guides
- **AspectRatioMaskView**: Custom UIView that creates letterbox masking
- **DrillSelectionViewController**: Modal interface for choosing practice drills
- **DrillInstructionView**: Overlay showing drill instructions and tips

### Key Components

#### Camera System
The camera system uses AVFoundation for:
- Real-time camera preview via `AVCaptureVideoPreviewLayer`
- Photo capture with `AVCapturePhotoOutput`
- Automatic camera permission handling
- Background session management

#### Overlay System
Composition guides are drawn using Core Graphics:
- **Rule of Thirds**: Grid lines with intersection points
- **Center Cross**: Horizontal and vertical center lines
- **Golden Ratio**: Spiral and grid based on φ (1.618...)
- **Diagonals**: Dynamic leading lines for composition

#### Aspect Ratio Masking
Intelligent letterboxing that:
- Calculates active area based on target aspect ratio
- Creates semi-transparent masks for excluded areas
- Maintains proper scaling across device sizes
- Provides smooth animated transitions

#### Focal Length Simulation
Field-of-view simulation through:
- Crop factor calculations for authentic feel
- Real-time preview layer resizing
- Maintains aspect ratio during cropping
- Covers ultra-wide (24mm) to portrait telephoto (85mm)

## Adding New Features

### Adding a New Composition Guide

1. **Update the CompositionGuide enum** in `Models.swift`:
```swift
enum CompositionGuide: Int, CaseIterable {
    // ... existing cases
    case myNewGuide = 4
    
    var displayName: String {
        switch self {
        // ... existing cases
        case .myNewGuide: return "My New Guide"
        }
    }
    
    var shortName: String {
        switch self {
        // ... existing cases
        case .myNewGuide: return "MNG"
        }
    }
}
```

2. **Add drawing logic** in `CompositionOverlayView.swift`:
```swift
private func drawGuide(_ guide: CompositionGuide, in frame: CGRect, context: CGContext) {
    switch guide {
    // ... existing cases
    case .myNewGuide:
        drawMyNewGuide(in: frame, context: context)
    }
}

private func drawMyNewGuide(in frame: CGRect, context: CGContext) {
    // Your custom drawing code here
    // Use Core Graphics to draw lines, shapes, etc.
}
```

3. **Update the renderer** in `CompositionOverlayRenderer` class with the same drawing method.

### Adding a New Aspect Ratio

1. **Update the AspectRatio enum** in `Models.swift`:
```swift
enum AspectRatio: Int, CaseIterable {
    // ... existing cases
    case myRatio = 4
    
    var displayName: String {
        switch self {
        // ... existing cases
        case .myRatio: return "X:Y"
        }
    }
    
    var ratio: CGFloat {
        switch self {
        // ... existing cases
        case .myRatio: return X.0 / Y.0  // Replace with actual ratio
        }
    }
}
```

2. **Update the button creation** in `CameraViewController.swift`:
```swift
// Add your new ratio to the aspectRatios array in setupBottomToolbar()
let aspectRatios: [AspectRatio] = [.threeByTwo, .fourByFive, .oneByOne, .sixteenByNine, .myRatio]
```

### Adding a New Focal Length

1. **Update the FocalLength enum** in `Models.swift`:
```swift
enum FocalLength: Int, CaseIterable {
    // ... existing cases
    case mmXX = 4  // Replace XX with focal length
    
    var displayName: String {
        switch self {
        // ... existing cases
        case .mmXX: return "XXmm"
        }
    }
    
    var cropFactor: CGFloat {
        switch self {
        // ... existing cases
        case .mmXX: return Y.Y  // Crop factor (1.0 = no crop, higher = more crop)
        }
    }
}
```

2. **Update the button creation** in `CameraViewController.swift`:
```swift
// Add your new focal length to the focalLengths array in setupSideToolbar()
let focalLengths: [FocalLength] = [.mm24, .mm35, .mm50, .mm85, .mmXX]
```

### Adding New Practice Drills

1. **Add to the drill library** in `Models.swift`:
```swift
extension PracticeDrill {
    static let library: [PracticeDrill] = [
        // ... existing drills
        PracticeDrill(
            id: "unique_drill_id",
            title: "Drill Title",
            instruction: "Short instruction text",
            description: "Detailed description of the drill",
            suggestedGuides: [.ruleOfThirds], // Relevant guides
            difficulty: .beginner, // or .intermediate, .advanced
            category: .basics // Choose appropriate category
        )
    ]
}
```

2. **Add new categories if needed**:
```swift
enum DrillCategory: String, CaseIterable {
    // ... existing categories
    case myCategory = "My Category"
}
```

## Technical Requirements

### iOS Requirements
- **Minimum iOS Version**: iOS 13.0+
- **Target Device**: iPhone (Portrait orientation only)
- **Frameworks**: UIKit, AVFoundation, Photos

### Permissions Required
- **Camera**: For live camera preview and photo capture
- **Photo Library**: For saving practice photos

### Performance Considerations
- Camera session runs on background queue for smooth UI
- Overlay drawing is optimized for real-time performance
- Memory management prevents retention cycles
- Efficient Core Graphics rendering

## Build Instructions

### Development Setup
1. Open `CameraAppDemo.xcodeproj` in Xcode 15.0+
2. Set your development team in project settings
3. Connect iPhone device (camera features require physical device)
4. Build and run the project

### TestFlight Build
1. Archive the project in Xcode
2. Upload to App Store Connect
3. Create TestFlight build
4. Add internal/external testers
5. Distribute for testing

### App Store Submission
1. Ensure all metadata is complete in App Store Connect
2. Add app screenshots and descriptions
3. Set pricing and availability
4. Submit for review
5. Monitor review status and respond to feedback

## Troubleshooting

### Common Issues

**Camera not working in simulator**
- Solution: Camera features require physical iOS device

**Overlays not appearing**
- Check that guides are enabled in the side toolbar
- Verify overlay view is properly initialized
- Ensure drawing context is valid

**Aspect ratio masking incorrect**
- Verify aspect ratio calculations in `calculateActiveFrame()`
- Check device orientation handling
- Ensure constraint setup is correct

**Photo capture failing**
- Verify camera permissions are granted
- Check photo library permissions for saving
- Ensure capture session is running

**Performance issues**
- Profile with Instruments to identify bottlenecks
- Optimize Core Graphics drawing code
- Reduce overlay complexity if needed

### Debug Tips
- Use Xcode's View Debugger to inspect UI hierarchy
- Enable Core Animation debugging for layer issues
- Use Console app to monitor device logs during testing
- Test on multiple device sizes and iOS versions

## Future Enhancement Ideas

### Potential Features
- **Custom Grid Creation**: Allow users to create custom overlay patterns
- **Composition Analysis**: AI-powered feedback on captured images
- **Progress Tracking**: Track improvement over time with statistics
- **Social Sharing**: Share practice photos with composition overlays
- **Video Mode**: Apply composition guides to video recording
- **Landscape Support**: Extend app to work in landscape orientation
- **iPad Support**: Optimize interface for larger screens
- **Advanced Tutorials**: Interactive tutorials for composition techniques

### Technical Improvements
- **SwiftUI Migration**: Modernize UI using SwiftUI framework
- **Core Data Integration**: Persist user settings and progress
- **CloudKit Sync**: Sync settings across devices
- **Machine Learning**: Smart subject detection for better guide placement
- **ARKit Integration**: Augmented reality composition assistance

## License and Credits

This project is created for photography education and practice. The app implements standard photography composition techniques that are widely taught and used in the photography community.

### Third-Party Resources
- Uses Apple's AVFoundation framework for camera functionality
- Implements standard golden ratio mathematical calculations
- Follows iOS Human Interface Guidelines for design patterns

---

For technical support or questions about extending the app, refer to the inline code comments and Apple's developer documentation for AVFoundation and UIKit.