import 'package:firebase_core/firebase_core.dart';

class FirebaseService {
  static Future<void> initialize() async {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'your-api-key',
        appId: 'your-app-id',
        messagingSenderId: 'your-messaging-sender-id',
        projectId: 'your-project-id',
        storageBucket: 'your-storage-bucket',
        // For Android
        androidClientId: 'your-android-client-id',
        // For iOS
        iosClientId: 'your-ios-client-id',
        iosBundleId: 'com.example.snapchatCameraApp',
      ),
    );
  }
}