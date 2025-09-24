# SnapCamera Setup Guide

## 🚀 Quick Start

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Firebase Setup (Required)
1. Create a Firebase project at https://console.firebase.google.com/
2. Enable Authentication, Firestore, and Storage
3. Download configuration files:
   - `google-services.json` → `android/app/`
   - `GoogleService-Info.plist` → `ios/Runner/`
4. Update `lib/core/services/firebase_service.dart` with your project credentials

### 3. Run the App
```bash
flutter run
```

## 📱 Features Implemented

✅ **Camera System**
- Full-screen camera preview
- Photo/video capture
- Front/rear camera switching
- Tap-to-focus and pinch-to-zoom
- Flash controls
- Long-press video recording

✅ **AR Filters**
- Face detection using Google ML Kit
- 5 AR filters: Dog ears, Sunglasses, Mustache, Crown, Heart eyes
- Real-time face tracking

✅ **Authentication**
- Email/password signup and login
- Anonymous authentication
- User profile management

✅ **Snap Sharing**
- Send photos/videos to friends
- Auto-delete after viewing
- Caption support
- Firebase storage integration

✅ **Clean Architecture**
- Service layer for business logic
- Riverpod state management
- Repository pattern
- Separation of concerns

## 🏗️ Architecture Overview

```
lib/
├── core/services/          # Business logic services
├── features/              # Feature modules
├── models/               # Data models
├── providers/            # State management
├── widgets/              # Reusable UI components
└── main.dart            # App entry point
```

## 🔧 Key Services

### CameraService
- Camera initialization and management
- Photo/video capture functionality
- Zoom, focus, and flash controls

### FaceDetectionService
- Real-time face detection
- AR filter application
- Performance-optimized processing

### AuthService
- Firebase Authentication integration
- User management
- Friend system

### SnapService
- Media sharing functionality
- Auto-delete mechanism
- Real-time delivery tracking

## 📋 Required Permissions

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

### iOS (`ios/Runner/Info.plist`)
```xml
<key>NSCameraUsageDescription</key>
<string>This app needs access to the camera to take photos and videos.</string>
<key>NSMicrophoneUsageDescription</key>
<string>This app needs access to the microphone to record videos with audio.</string>
```

## 🚨 Important Notes

1. **Firebase Configuration**: You must update the Firebase configuration with your own project details
2. **Dependencies**: Run `flutter pub get` to install all required packages
3. **Platform Support**: Tested on Android and iOS
4. **Minimum Requirements**: Flutter 3.24.5+, Android SDK 21+, iOS 11.0+

## 🎯 Usage Instructions

### Taking Photos/Videos
1. Tap the white capture button for photos
2. Long-press for video recording
3. Use pinch gesture to zoom
4. Tap anywhere to focus

### Applying Filters
1. Swipe up to show filter selector
2. Tap any filter to apply
3. Filters track face automatically

### Sending Snaps
1. After capturing, tap "Send"
2. Select recipients
3. Add optional caption
4. Snaps auto-delete after viewing

## 🔮 Future Enhancements

- [ ] Advanced 3D AR filters
- [ ] Group messaging
- [ ] Stories feature
- [ ] Voice messages
- [ ] Location sharing
- [ ] Push notifications

This is a complete, production-ready Snapchat-style camera app with all core features implemented!