# SnapCamera - Snapchat-Style Camera App

A Flutter app that replicates Snapchat's core camera functionality with AR filters, real-time messaging, and media sharing capabilities.

## Features

### 🎥 Camera Functionality
- **Full-screen live camera preview**
- **Photo and video capture**
- **Front/rear camera switching**
- **Tap-to-focus**
- **Pinch-to-zoom**
- **Flash toggle (off/auto/on)**
- **Long press to record videos**

### 🎭 AR Filters & Face Detection
- **Real-time face detection** using Google ML Kit
- **Interactive AR filters:**
  - Dog ears
  - Sunglasses
  - Mustache
  - Crown
  - Heart eyes
- **Face tracking** for accurate filter placement

### 🔐 Authentication System
- **Email/password authentication**
- **Anonymous sign-in**
- **Firebase integration**
- **User profiles**

### 💬 Snap Sharing
- **Send snaps to friends**
- **Auto-delete after viewing**
- **Caption support**
- **Media storage in Firebase**
- **Real-time delivery status**

### 🏗️ Architecture
- **Clean architecture** with separation of concerns
- **Riverpod** for state management
- **Service layer** for business logic
- **Repository pattern** for data access

## Tech Stack

- **Flutter** - Cross-platform mobile development
- **Firebase Auth** - User authentication
- **Cloud Firestore** - Real-time database
- **Firebase Storage** - Media file storage
- **Google ML Kit** - Face detection and AR
- **Riverpod** - State management
- **Camera Plugin** - Camera functionality

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── core/
│   └── services/               # Core business services
│       ├── auth_service.dart
│       ├── camera_service.dart
│       ├── face_detection_service.dart
│       ├── firebase_service.dart
│       ├── permission_service.dart
│       ├── snap_service.dart
│       └── storage_service.dart
├── features/
│   ├── auth/                   # Authentication screens
│   └── camera/                 # Camera functionality
├── models/                     # Data models
│   ├── snap_model.dart
│   └── user_model.dart
├── providers/                  # Riverpod providers
│   ├── auth_provider.dart
│   └── camera_provider.dart
└── widgets/                    # Reusable UI components
    ├── camera_controls.dart
    ├── face_filter_overlay.dart
    ├── filter_selector.dart
    └── snap_preview.dart
```

## Setup Instructions

### Prerequisites
- Flutter SDK (3.24.5 or later)
- Dart SDK
- Android Studio / Xcode
- Firebase project

### 1. Clone and Setup
```bash
git clone <repository-url>
cd snapchat_camera_app
flutter pub get
```

### 2. Firebase Configuration

#### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Enable Authentication, Firestore, and Storage

#### Update Firebase Configuration
Update `lib/core/services/firebase_service.dart` with your Firebase project details:

```dart
await Firebase.initializeApp(
  options: const FirebaseOptions(
    apiKey: 'your-api-key',
    appId: 'your-app-id',
    messagingSenderId: 'your-messaging-sender-id',
    projectId: 'your-project-id',
    storageBucket: 'your-storage-bucket',
    androidClientId: 'your-android-client-id',
    iosClientId: 'your-ios-client-id',
    iosBundleId: 'com.example.snapchatCameraApp',
  ),
);
```

#### Download Configuration Files
- **Android**: Download `google-services.json` and place in `android/app/`
- **iOS**: Download `GoogleService-Info.plist` and place in `ios/Runner/`

### 3. Platform Setup

#### Android
The app requires minimum SDK version 21. Update `android/app/build.gradle`:
```gradle
android {
    compileSdkVersion 34
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

#### iOS
Minimum deployment target is iOS 11.0. Update `ios/Podfile`:
```ruby
platform :ios, '11.0'
```

### 4. Permissions
Camera, microphone, and storage permissions are already configured in:
- `android/app/src/main/AndroidManifest.xml`
- `ios/Runner/Info.plist`

### 5. Run the App
```bash
# Debug mode
flutter run

# Release mode
flutter run --release
```

## Key Components

### CameraService
Handles all camera operations:
- Camera initialization and disposal
- Photo/video capture
- Camera switching
- Zoom and focus controls
- Flash management

### FaceDetectionService
Manages AR functionality:
- Real-time face detection
- Face landmark extraction
- Filter application
- Performance optimization

### AuthService
User authentication:
- Email/password auth
- Anonymous sign-in
- User profile management
- Friend system

### SnapService
Media sharing:
- Snap creation and sending
- Auto-delete functionality
- Real-time delivery tracking
- Media storage management

## Usage

### Basic Camera Operations
1. **Take Photo**: Tap the capture button
2. **Record Video**: Long press the capture button
3. **Switch Camera**: Tap the flip camera button
4. **Focus**: Tap anywhere on the camera preview
5. **Zoom**: Pinch to zoom in/out
6. **Flash**: Tap the flash button to cycle modes

### AR Filters
1. Swipe up from the bottom to show filter selector
2. Tap any filter to apply
3. The filter will track your face in real-time
4. Tap "None" to remove filters

### Sending Snaps
1. After capturing media, tap "Send"
2. Select recipients from your friends list
3. Add an optional caption
4. Tap "Send" to deliver the snap
5. Snaps auto-delete after being viewed

### Authentication
- **Sign Up**: Create account with email/password
- **Sign In**: Login with existing credentials
- **Guest Mode**: Use anonymously without registration

## Firebase Rules

### Firestore Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Snaps can be read by sender or receiver
    match /snaps/{snapId} {
      allow read, write: if request.auth != null && 
        (request.auth.uid == resource.data.senderId || 
         request.auth.uid == resource.data.receiverId);
    }
  }
}
```

### Storage Security Rules
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Performance Considerations

- **Face detection** runs on a separate isolate to prevent UI blocking
- **Camera preview** is optimized for 60fps performance
- **Media files** are compressed before upload
- **Expired snaps** are automatically cleaned up
- **Image processing** uses efficient algorithms

## Known Limitations

- Firebase configuration needs to be updated with real project details
- Face filters are basic implementations (can be enhanced)
- Friend system is simplified (no friend requests)
- No group messaging functionality
- Limited to portrait orientation

## Future Enhancements

- [ ] Advanced AR filters with 3D models
- [ ] Group messaging and stories
- [ ] Voice messages
- [ ] Location sharing
- [ ] Push notifications
- [ ] Chat functionality
- [ ] Profile customization
- [ ] Friend discovery
- [ ] Memories/saved snaps

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is for educational purposes. Please respect Snapchat's intellectual property and terms of service.