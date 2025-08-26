# ComposeIQ - Photography Composition Training App

ComposeIQ is an iOS app designed to help photographers practice and improve their composition skills through interactive guides, aspect ratio training, focal length simulation, and guided practice drills.

## Features

### 🎯 Core Features
- **Live Camera View**: Real-time camera preview with overlay guides
- **Composition Guides**: Rule of Thirds, Golden Ratio, Center Cross, and Diagonals
- **Aspect Ratio Training**: Practice with 3:2, 4:5, 1:1, and 16:9 ratios
- **Focal Length Simulation**: Experience 24mm, 35mm, 50mm, and 85mm perspectives
- **Practice Drills**: Guided exercises to train your compositional eye
- **Photo Capture**: Save practice photos with or without guides

### 🎨 Design
- Clean, minimal interface with black/white theme and teal accents
- Intuitive toolbar layout for quick access to features
- Responsive design that works across different iPhone sizes

## Project Structure

```
CameraAppDemo/
├── AppDelegate.swift          # App lifecycle management
├── SceneDelegate.swift        # Scene management for iOS 13+
├── ViewController.swift       # Main camera interface
├── CameraManager.swift        # AVFoundation camera handling
├── CompositionGuides.swift    # Guide overlay system
├── PracticeDrills.swift       # Drill library and instruction UI
├── Info.plist                 # App configuration and permissions
├── Assets.xcassets/           # App icons and images
└── Base.lproj/               # Storyboard files
```

## Key Components

### CameraManager
Handles all camera operations using AVFoundation:
- Camera session management
- Photo capture
- Focal length simulation via zoom
- Permission handling

### CompositionGuidesView
Custom UIView that draws composition overlays:
- Rule of Thirds grid
- Golden Ratio lines and spiral
- Center cross guides
- Diagonal guidelines

### AspectRatioMaskView
Creates letterbox effects for aspect ratio training:
- Masks areas outside selected ratio
- Visual feedback for crop boundaries
- Supports all common photo ratios

### PracticeDrillsManager
Manages the library of composition exercises:
- Categorized drill system
- Difficulty progression
- Interactive instruction overlays

## Adding New Features

### Adding New Composition Guides

1. **Add Guide Type**:
```swift
// In CompositionGuides.swift
enum GuideType: String, CaseIterable {
    case ruleOfThirds = "Rule of Thirds"
    case centerCross = "Center Cross"
    case goldenRatio = "Golden Ratio"
    case diagonals = "Diagonals"
    case newGuide = "New Guide Name"  // Add here
}
```

2. **Implement Drawing Logic**:
```swift
// In CompositionGuidesView.draw()
case .newGuide:
    drawNewGuide(in: rect, context: context)
```

3. **Add Drawing Method**:
```swift
private func drawNewGuide(in rect: CGRect, context: CGContext) {
    // Your custom drawing code here
    // Use context.move(to:) and context.addLine(to:) for lines
    // Call context.strokePath() when done
}
```

4. **Add Icon**:
```swift
// In ViewController.iconName(for:)
case .newGuide:
    return "your.sf.symbol.name"
```

### Adding New Aspect Ratios

1. **Add Ratio Type**:
```swift
// In CameraManager.swift
enum AspectRatio: String, CaseIterable {
    case ratio3_2 = "3:2"
    case ratio4_5 = "4:5"
    case ratio1_1 = "1:1"
    case ratio16_9 = "16:9"
    case newRatio = "X:Y"  // Add here
}
```

2. **Define Ratio Value**:
```swift
var value: CGFloat {
    switch self {
    case .ratio3_2: return 3.0 / 2.0
    case .ratio4_5: return 4.0 / 5.0
    case .ratio1_1: return 1.0
    case .ratio16_9: return 16.0 / 9.0
    case .newRatio: return X.0 / Y.0  // Your ratio
    }
}
```

### Adding New Focal Lengths

1. **Add Focal Length**:
```swift
// In CameraManager.swift
enum FocalLength: String, CaseIterable {
    case mm24 = "24mm"
    case mm35 = "35mm" 
    case mm50 = "50mm"
    case mm85 = "85mm"
    case newFocal = "XXmm"  // Add here
}
```

2. **Define Zoom Factor**:
```swift
var zoomFactor: CGFloat {
    switch self {
    case .mm24: return 1.0
    case .mm35: return 1.4
    case .mm50: return 2.0
    case .mm85: return 3.4
    case .newFocal: return X.X  // Your zoom factor
    }
}
```

### Adding New Practice Drills

1. **Create Drill**:
```swift
// In PracticeDrills.swift createDrillsLibrary()
PracticeDrill(
    id: "unique_drill_id",
    title: "Drill Title",
    instruction: "Detailed instruction text that guides the user...",
    recommendedGuides: [.ruleOfThirds, .goldenRatio],  // Optional
    category: .composition,  // or .lighting, .subjects, .perspective
    difficulty: .beginner    // or .intermediate, .advanced
)
```

2. **Add to Library**:
```swift
// Add your drill to the return array in createDrillsLibrary()
return [
    // ... existing drills
    your_new_drill,
]
```

### Adding New Drill Categories

1. **Add Category**:
```swift
enum DrillCategory: String, CaseIterable {
    case composition = "Composition"
    case lighting = "Lighting"
    case subjects = "Subjects"
    case perspective = "Perspective"
    case newCategory = "New Category"  // Add here
}
```

2. **Create Drills**: Add drills using the new category

## Building and Testing

### Requirements
- Xcode 15.0+
- iOS 17.0+
- Physical iOS device (camera required)

### Setup
1. Open `CameraAppDemo.xcodeproj` in Xcode
2. Select your development team in project settings
3. Connect an iOS device
4. Build and run (⌘R)

### Testing Camera Features
- Test on physical device only (Simulator doesn't have camera)
- Grant camera and photo library permissions when prompted
- Test all composition guides and aspect ratios
- Verify photo saving functionality
- Test practice drills and guide recommendations

## App Store Preparation

### Required Assets
- App Icon (1024x1024 for App Store, various sizes for app)
- Screenshots for different device sizes
- App description and keywords
- Privacy policy (camera and photo access)

### TestFlight Checklist
- [ ] All features working on physical devices
- [ ] Camera permissions properly handled
- [ ] Photo saving works correctly
- [ ] UI looks good on all supported device sizes
- [ ] No crashes during normal use
- [ ] App follows iOS design guidelines

### App Store Submission
1. Archive build in Xcode
2. Upload to App Store Connect
3. Submit for review
4. Respond to any feedback from Apple

## Architecture Notes

### Design Patterns
- **Delegate Pattern**: CameraManager communicates with ViewController
- **MVC**: Clean separation of model, view, and controller logic
- **Factory Pattern**: PracticeDrillsManager creates drill instances

### Performance Considerations
- Camera session runs on background queue
- UI updates happen on main queue
- Guide drawing optimized for real-time performance
- Memory management with weak references

### Accessibility
- All buttons have accessibility labels
- VoiceOver support for navigation
- High contrast mode compatibility

## Troubleshooting

### Common Issues

**Camera not working**:
- Check device permissions in Settings > Privacy > Camera
- Ensure running on physical device, not simulator
- Verify camera isn't being used by another app

**Guides not appearing**:
- Check that guide is toggled on (button should be teal)
- Verify CompositionGuidesView is added to view hierarchy
- Ensure setNeedsDisplay() is called after guide changes

**Aspect ratio mask incorrect**:
- Check AspectRatio enum values are correct
- Verify mask view frame matches camera preview
- Test on different device orientations

**Photos not saving**:
- Check photo library permissions
- Verify PHPhotoLibrary authorization status
- Check for errors in save completion handler

## Contributing

When adding new features:
1. Follow existing code style and patterns
2. Add comprehensive comments
3. Test thoroughly on multiple devices
4. Update this documentation
5. Consider accessibility implications

## License

Copyright © 2025 ComposeIQ. All rights reserved.