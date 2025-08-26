# ComposeIQ - Photography Composition Training App

ComposeIQ is an iOS app designed to help photographers practice and improve their composition skills through interactive overlays, aspect ratio simulation, focal length "feels," and guided practice drills.

## Features

### Core Functionality
- **Live Camera View with Composition Overlays**
  - Rule of Thirds grid
  - Center Cross
  - Golden Ratio with spiral
  - Dynamic Diagonals
  
- **Aspect Ratio Simulation**
  - 3:2 (Classic DSLR)
  - 4:5 (Instagram Portrait)
  - 1:1 (Square Format)
  - 16:9 (Cinematic)
  
- **Focal Length Simulation**
  - 24mm (Wide Angle)
  - 35mm (Environmental)
  - 50mm (Normal)
  - 85mm (Portrait)
  
- **Practice Drills**
  - 12 structured exercises across difficulty levels
  - Categories: Basics, Lines & Shapes, Balance, Depth, Storytelling
  - On-screen instructions with suggested guides
  
- **Photo Capture**
  - Save photos with or without overlay guides
  - Automatic save to photo library

## Architecture

### Project Structure
```
ComposeIQ/
├── Models/
│   ├── CompositionGuide.swift    # Overlay drawing logic
│   ├── AspectRatio.swift         # Aspect ratio calculations
│   ├── FocalLength.swift         # Focal length simulation
│   └── PracticeDrill.swift       # Drill definitions
├── Views/
│   ├── CameraViewController.swift # Main camera interface
│   ├── CompositionOverlayView.swift
│   ├── AspectRatioMaskView.swift
│   ├── DrillInstructionView.swift
│   └── DrillsListViewController.swift
├── Services/
│   └── CameraService.swift       # AVFoundation wrapper
├── AppDelegate.swift
├── SceneDelegate.swift
└── Info.plist
```

## Extending the App

### Adding New Composition Guides

1. Add a new case to the `CompositionGuide` enum in `Models/CompositionGuide.swift`:
```swift
enum CompositionGuide: String, CaseIterable {
    // ... existing cases ...
    case yourNewGuide = "Your New Guide"
}
```

2. Add an icon for the guide:
```swift
var icon: String {
    switch self {
    // ... existing cases ...
    case .yourNewGuide:
        return "your.icon.name"
    }
}
```

3. Implement the drawing logic:
```swift
func drawGuide(in rect: CGRect, context: CGContext) {
    switch self {
    // ... existing cases ...
    case .yourNewGuide:
        drawYourNewGuide(in: rect, context: context)
    }
}

private func drawYourNewGuide(in rect: CGRect, context: CGContext) {
    // Your drawing code here
    context.setStrokeColor(UIColor.white.withAlphaComponent(0.7).cgColor)
    context.setLineWidth(1.0)
    // Draw your guide...
}
```

### Adding New Aspect Ratios

1. Add a new case to the `AspectRatio` enum in `Models/AspectRatio.swift`:
```swift
enum AspectRatio: String, CaseIterable {
    // ... existing cases ...
    case yourRatio = "X:Y"
}
```

2. Define the ratio value:
```swift
var ratio: CGFloat {
    switch self {
    // ... existing cases ...
    case .yourRatio:
        return X.0 / Y.0
    }
}
```

3. Add an icon:
```swift
var icon: String {
    switch self {
    // ... existing cases ...
    case .yourRatio:
        return "your.ratio.icon"
    }
}
```

### Adding New Practice Drills

Add new drills to the static array in `Models/PracticeDrill.swift`:

```swift
static let drills: [PracticeDrill] = [
    // ... existing drills ...
    PracticeDrill(
        id: "unique-drill-id",
        title: "Your Drill Title",
        description: "Brief description",
        instructions: "Detailed instructions for the user",
        suggestedGuide: .ruleOfThirds, // or another guide
        difficulty: .intermediate,
        category: .balance
    )
]
```

### Customizing UI Theme

The app uses a black/white/teal color scheme. To modify colors:

1. **Teal Accent Color**: Search for `UIColor(red: 0.0, green: 0.7, blue: 0.7, alpha: 1.0)`
2. **Background Colors**: Modify alpha values in toolbar backgrounds
3. **Overlay Colors**: Adjust in `CompositionGuide.swift` drawing methods

## Building the App

### Requirements
- Xcode 13.0 or later
- iOS 14.0 or later
- Swift 5.5 or later

### Setup
1. Open the project in Xcode
2. Select your development team in project settings
3. Update the bundle identifier if needed
4. Build and run on a physical device (camera required)

### Permissions
The app requires the following permissions (already configured in Info.plist):
- Camera access for live preview
- Photo library access for saving captured photos

## TestFlight Distribution

1. Archive the app in Xcode (Product → Archive)
2. Upload to App Store Connect
3. Configure TestFlight build:
   - Add external testers
   - Provide test information
   - Submit for review

## App Store Submission

### Required Assets
- App icon (1024x1024)
- Screenshots for required device sizes
- App description and keywords
- Privacy policy URL (if collecting user data)

### Review Guidelines
- Ensure all features work as described
- Test on multiple device sizes
- Verify permission request messages are clear
- Check for any crashes or performance issues

## Troubleshooting

### Common Issues

1. **Camera not showing**: Check camera permissions in Settings
2. **Focal length not changing**: Ensure device supports zoom
3. **Photos not saving**: Verify photo library permissions
4. **Overlay not visible**: Check overlay toggle button state

### Performance Optimization
- Overlay drawing is optimized for real-time rendering
- Camera session runs on background queue
- UI updates on main thread only

## Future Enhancements

Potential features for future versions:
- Video recording with overlays
- Custom grid creation
- Composition analysis
- Social sharing features
- Apple Watch companion app
- Widget for quick access

## Support

For support or feature requests, please contact the development team.

---

Built with Swift and AVFoundation for iOS.