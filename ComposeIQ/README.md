# ComposeIQ - Photography Composition Training App

ComposeIQ is an iOS app designed to help photographers practice and improve their composition skills through interactive guides, aspect ratio simulation, and practice drills.

## Features

### 📸 Camera Live View with Overlays
- Real-time camera preview with composition guides
- Toggle between different guides:
  - Rule of Thirds grid
  - Center Cross
  - Golden Ratio (phi grid with spiral)
  - Diagonal lines
- Semi-transparent white overlays for clear visibility

### 📐 Aspect Ratio Simulation
- Switch between popular aspect ratios:
  - 3:2 (Classic 35mm)
  - 4:5 (Medium format / Instagram)
  - 1:1 (Square format)
  - 16:9 (Cinematic)
- Letterbox masking to simulate exact aspect ratios

### 🎯 Focal Length Simulation
- Experience different focal length perspectives:
  - 24mm (Wide angle)
  - 35mm (Standard wide)
  - 50mm (Normal)
  - 85mm (Portrait)
- Simulated through intelligent field-of-view cropping

### 📚 Practice Drills
- Curated library of composition exercises
- Each drill includes:
  - Clear instructions
  - Recommended composition guide
  - Helpful tips
- Examples: "Rule of Thirds Portrait", "Leading Lines", "Golden Ratio Spiral"

### 💾 Photo Capture
- Capture photos with or without guide overlays
- Save directly to device photo library
- Flash control support

## Design

- **Color Scheme**: Clean black/white interface with teal accent color
- **Layout**: 
  - Bottom toolbar: Shutter button, aspect ratio selector, focal length selector
  - Side toolbar: Guide toggles and drill selector
  - Top toolbar: Flash toggle and overlay visibility toggle
- **Minimal UI**: Focus on the camera view with unobtrusive controls

## Technical Architecture

### Project Structure
```
ComposeIQ/
├── Models/
│   ├── CompositionGuide.swift     # Guide types enum
│   ├── AspectRatio.swift          # Aspect ratio definitions
│   ├── FocalLength.swift          # Focal length settings
│   └── PracticeDrill.swift        # Drill data structures
├── Views/
│   ├── CameraView.swift           # Main camera interface
│   ├── CameraPreviewView.swift    # AVFoundation preview wrapper
│   ├── CompositionGuidesView.swift # Guide overlay rendering
│   ├── AspectRatioMaskView.swift  # Letterbox effect
│   ├── [Toolbar Views]            # UI control components
│   └── [Picker Views]             # Selection interfaces
├── ViewModels/
│   └── CameraViewModel.swift      # Main business logic
├── Services/
│   └── CameraService.swift        # Camera/AVFoundation management
└── Resources/
    └── Assets.xcassets            # App icons and colors
```

### Key Technologies
- **SwiftUI**: Modern declarative UI framework
- **AVFoundation**: Camera access and control
- **Photos Framework**: Photo library integration
- **Combine**: Reactive programming for state management

## How to Build

1. Open `ComposeIQ.xcodeproj` in Xcode 15.0 or later
2. Select your development team in project settings
3. Connect an iOS device (camera access requires real device)
4. Build and run (⌘R)

## Extending the App

### Adding New Composition Guides

1. Add new case to `CompositionGuide` enum in `Models/CompositionGuide.swift`
2. Implement the overlay drawing in `CompositionGuidesView.swift`
3. The guide will automatically appear in the side toolbar

Example:
```swift
// In CompositionGuide.swift
case fibonacci = "Fibonacci Spiral"

// In CompositionGuidesView.swift
case .fibonacci:
    FibonacciOverlay(size: geometry.size)
```

### Adding New Practice Drills

Add new drill to the static array in `Models/PracticeDrill.swift`:

```swift
PracticeDrill(
    title: "Your Drill Name",
    instruction: "Clear instruction for the user",
    recommendedGuide: .ruleOfThirds,  // or nil
    tips: [
        "Tip 1",
        "Tip 2"
    ]
)
```

### Adding New Aspect Ratios

1. Add new case to `AspectRatio` enum in `Models/AspectRatio.swift`
2. Define the ratio value and icon
3. The aspect ratio will automatically appear in the picker

## App Store Submission

### Required Steps

1. **App Icon**: Add 1024x1024 icon to Assets.xcassets
2. **Bundle ID**: Update in project settings
3. **Version**: Set appropriate version number
4. **Privacy Descriptions**: Already included in Info.plist
   - Camera usage
   - Photo library usage
5. **Screenshots**: Capture for all required device sizes
6. **App Description**: Highlight key features and benefits

### TestFlight Setup

1. Archive the app (Product → Archive)
2. Upload to App Store Connect
3. Configure TestFlight beta testing
4. Invite testers via email or public link

## Performance Considerations

- Camera session runs on dedicated queue
- Overlays use lightweight Path drawing
- Focal length simulation uses view cropping (no actual zoom)
- Photo capture happens asynchronously

## Future Enhancements

- [ ] AR-based composition guides
- [ ] AI-powered composition analysis
- [ ] Social sharing features
- [ ] Progress tracking and statistics
- [ ] Custom drill creation
- [ ] Video recording with guides
- [ ] iPad support with enhanced UI

## Support

For questions or issues:
- Review the inline code documentation
- Check AVFoundation documentation for camera-related issues
- Ensure proper device permissions are granted

## License

Copyright © 2024 ComposeIQ. All rights reserved.