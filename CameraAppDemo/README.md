# ComposeIQ - Photography Composition Training App

ComposeIQ is a mobile app designed to help photographers practice and improve their composition skills. The app overlays composition guides on live camera views, simulates different focal lengths, and provides guided practice drills to train the photographer's eye.

## Features

### 🎯 Core Features

1. **Live Camera Preview with Composition Overlays**
   - Real-time camera feed with customizable composition guides
   - Support for multiple guide types: Rule of Thirds, Golden Ratio, Center Cross, Diagonals
   - Semi-transparent white overlays for clear visibility

2. **Aspect Ratio Simulation**
   - Support for 3:4, 4:5, 1:1, and 16:9 aspect ratios
   - Letterbox effect to mask areas outside selected ratio
   - Visual indication of cropped areas

3. **Focal Length "Feels"**
   - Simulate 24mm (wide angle), 35mm, 50mm (normal), and 85mm (telephoto) perspectives
   - Field-of-view cropping rather than digital zoom
   - Visual feedback showing focal length simulation

4. **Practice Drills**
   - 8 built-in composition exercises
   - Difficulty levels: Beginner, Intermediate, Advanced
   - Contextual overlays and instructions for each drill
   - Automatic guide suggestions based on drill type

5. **Photo Capture & Save**
   - Capture photos with composition overlays
   - Option to save with or without guides visible
   - Automatic photo library integration

### 🎨 Design

- **Clean, minimal UI** with black/white color scheme
- **Teal accent color** (#30B0C7) for interactive elements
- **Bottom toolbar** with shutter button and aspect ratio selector
- **Side toolbar** with guide toggles, drill selector, and focal length controls

## Architecture

### 📁 File Structure

```
CameraAppDemo/
├── ViewController.swift           # Main camera view controller
├── CameraOverlayView.swift       # Overlay rendering and management
├── DrillsViewController.swift    # Drill selection interface
├── CompositionGuide.swift        # Guide types and rendering logic
├── AspectRatio.swift            # Aspect ratio calculations
├── FocalLength.swift            # Focal length simulation
├── PracticeDrill.swift          # Drill management system
├── PhotoCaptureProcessor.swift  # Photo processing with overlays
├── Info.plist                   # App configuration and permissions
└── Assets.xcassets/             # App icons and images
```

### 🏗️ Key Components

#### CameraOverlayView
The main overlay system that handles:
- Composition guide rendering
- Aspect ratio masking
- Focal length visualization
- Drill instruction display

#### CompositionGuideRenderer
Static rendering methods for each guide type:
- `drawRuleOfThirds()` - 3x3 grid
- `drawGoldenRatio()` - Golden ratio grid
- `drawCenterCross()` - Center alignment guides
- `drawDiagonals()` - Diagonal composition lines

#### DrillManager
Singleton pattern for managing practice drills:
- Drill activation/deactivation
- Difficulty-based filtering
- Current drill state tracking

## Adding New Features

### 🎯 Adding New Composition Guides

1. **Add to CompositionGuideType enum:**
```swift
enum CompositionGuideType: String, CaseIterable {
    case ruleOfThirds = "Rule of Thirds"
    case myNewGuide = "My New Guide"
    // ...
}
```

2. **Implement rendering logic:**
```swift
// In CompositionGuideRenderer class
private static func drawMyNewGuide(in rect: CGRect, context: CGContext) {
    // Your drawing code here
    context.move(to: CGPoint(x: 0, y: 0))
    context.addLine(to: CGPoint(x: rect.width, y: rect.height))
    context.strokePath()
}
```

3. **Add to switch statement in drawGuide():**
```swift
case .myNewGuide:
    drawMyNewGuide(in: rect, context: context)
```

### 📐 Adding New Aspect Ratios

1. **Add to AspectRatioType enum:**
```swift
enum AspectRatioType: String, CaseIterable {
    case myRatio = "2:3"
    
    var ratio: CGFloat {
        switch self {
        case .myRatio: return 2.0 / 3.0
        }
    }
}
```

2. **The aspect ratio calculation system will automatically handle the new ratio**

### 🔍 Adding New Focal Lengths

1. **Add to FocalLengthType enum:**
```swift
enum FocalLengthType: String, CaseIterable {
    case mm135 = "135mm"
    
    var zoomFactor: CGFloat {
        switch self {
        case .mm135: return 1.8  // More zoomed than 85mm
        }
    }
}
```

### 🎓 Adding New Practice Drills

1. **Add to PracticeDrillType enum:**
```swift
enum PracticeDrillType: String, CaseIterable {
    case myDrill = "my_drill"
    
    var title: String {
        switch self {
        case .myDrill: return "My Practice Drill"
        }
    }
    
    var instruction: String {
        switch self {
        case .myDrill: return "Instructions for my drill..."
        }
    }
}
```

2. **Optionally specify suggested guides:**
```swift
var suggestedGuides: [CompositionGuideType] {
    switch self {
    case .myDrill: return [.ruleOfThirds, .diagonals]
    }
}
```

## Development Setup

### 📋 Requirements

- **Xcode 14.0+**
- **iOS 15.0+** deployment target
- **Swift 5.0+**
- **Camera and Photo Library permissions**

### 🚀 Build Instructions

1. **Open the project:**
   ```bash
   open CameraAppDemo.xcodeproj
   ```

2. **Configure signing:**
   - Select your development team in Project Settings
   - Ensure bundle identifier is unique

3. **Set up permissions:**
   - Camera usage is already configured in Info.plist
   - Photo Library access is already configured

4. **Build and run:**
   - Select a physical device (camera required)
   - Build and run (⌘+R)

### 🧪 Testing

- **Physical device required** for camera functionality
- Test on multiple device sizes (iPhone SE, standard, Plus/Max)
- Verify camera permissions are properly requested
- Test photo saving functionality
- Validate overlay rendering performance

## Performance Considerations

### 📊 Optimization Tips

1. **Overlay Rendering:**
   - Overlays are drawn on-demand using Core Graphics
   - Minimal impact on camera preview performance
   - Efficient memory usage with custom drawing

2. **Camera Performance:**
   - Uses AVCaptureSession for optimal performance
   - Background queue for session management
   - Proper session lifecycle management

3. **Memory Management:**
   - Proper cleanup of capture sessions
   - Efficient image processing for photo capture
   - Minimal retain cycles with weak delegates

## Troubleshooting

### 🔧 Common Issues

**Camera not working:**
- Ensure device has camera capability
- Check camera permissions in Settings
- Verify Info.plist contains NSCameraUsageDescription

**Overlays not visible:**
- Check that guides are enabled via side toolbar
- Verify overlay view is properly added to view hierarchy
- Ensure overlay view frame matches camera preview

**Photo saving fails:**
- Check photo library permissions
- Verify NSPhotoLibraryAddUsageDescription in Info.plist
- Ensure device has sufficient storage space

**Build errors:**
- Verify Xcode version compatibility
- Check deployment target settings
- Ensure all files are included in target

## Future Enhancements

### 🚀 Planned Features

1. **Advanced Guides:**
   - Fibonacci spiral overlay
   - Custom grid configurations
   - Dynamic guide adaptation

2. **Enhanced Drills:**
   - Progress tracking
   - Skill assessment
   - Social sharing features

3. **Professional Features:**
   - RAW photo support
   - Custom overlay opacity
   - Export with metadata

4. **Educational Content:**
   - In-app tutorials
   - Composition theory explanations
   - Video lessons integration

## Support

For technical support or feature requests, please refer to the project documentation or contact the development team.

---

**ComposeIQ** - Practice Perfect Composition 📸