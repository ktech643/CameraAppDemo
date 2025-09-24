import 'dart:io';
import 'dart:typed_data';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

class FaceDetectionService {
  static final FaceDetector _faceDetector = GoogleMlKit.vision.faceDetector(
    FaceDetectorOptions(
      enableClassification: true,
      enableLandmarks: true,
      enableContours: true,
      enableTracking: true,
    ),
  );

  static bool _isProcessing = false;

  // Process camera image for face detection
  static Future<List<Face>> detectFaces(CameraImage cameraImage) async {
    if (_isProcessing) return [];
    
    _isProcessing = true;
    
    try {
      final inputImage = _inputImageFromCameraImage(cameraImage);
      if (inputImage == null) return [];
      
      final faces = await _faceDetector.processImage(inputImage);
      return faces;
    } catch (e) {
      print('Error detecting faces: $e');
      return [];
    } finally {
      _isProcessing = false;
    }
  }

  // Process image file for face detection
  static Future<List<Face>> detectFacesFromFile(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final faces = await _faceDetector.processImage(inputImage);
      return faces;
    } catch (e) {
      print('Error detecting faces from file: $e');
      return [];
    }
  }

  // Convert CameraImage to InputImage
  static InputImage? _inputImageFromCameraImage(CameraImage cameraImage) {
    try {
      final camera = CameraDescription(
        name: 'camera',
        lensDirection: CameraLensDirection.back,
        sensorOrientation: 90,
      );

      final sensorOrientation = camera.sensorOrientation;
      InputImageRotation? rotation;
      
      if (Platform.isIOS) {
        rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
      } else if (Platform.isAndroid) {
        var rotationCompensation = 
            orientations[camera.lensDirection == CameraLensDirection.front ? 1 : 0];
        
        if (rotationCompensation == null) return null;
        if (camera.lensDirection == CameraLensDirection.front) {
          rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
        } else {
          rotationCompensation = (sensorOrientation - rotationCompensation + 360) % 360;
        }
        
        rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
      }
      
      if (rotation == null) return null;

      final format = InputImageFormatValue.fromRawValue(cameraImage.format.raw);
      if (format == null || 
          (Platform.isAndroid && format != InputImageFormat.nv21) ||
          (Platform.isIOS && format != InputImageFormat.bgra8888)) return null;

      if (cameraImage.planes.length != 1) return null;
      final plane = cameraImage.planes.first;

      return InputImage.fromBytes(
        bytes: plane.bytes,
        metadata: InputImageMetadata(
          size: Size(cameraImage.width.toDouble(), cameraImage.height.toDouble()),
          rotation: rotation,
          format: format,
          bytesPerRow: plane.bytesPerRow,
        ),
      );
    } catch (e) {
      print('Error converting camera image: $e');
      return null;
    }
  }

  // Orientation mappings for Android
  static const Map<int, int> orientations = {
    0: 0,   // Portrait
    1: 90,  // Landscape left
    2: 180, // Portrait upside down
    3: 270, // Landscape right
  };

  // Dispose resources
  static Future<void> dispose() async {
    await _faceDetector.close();
  }

  // Check if face has smile
  static bool isSmiling(Face face) {
    return face.smilingProbability != null && face.smilingProbability! > 0.7;
  }

  // Check if eyes are open
  static bool areEyesOpen(Face face) {
    final leftEyeOpen = face.leftEyeOpenProbability != null && 
                       face.leftEyeOpenProbability! > 0.5;
    final rightEyeOpen = face.rightEyeOpenProbability != null && 
                        face.rightEyeOpenProbability! > 0.5;
    return leftEyeOpen && rightEyeOpen;
  }

  // Get face landmarks
  static Map<FaceLandmarkType, Point<int>?> getFaceLandmarks(Face face) {
    final landmarks = <FaceLandmarkType, Point<int>?>{};
    
    for (final landmark in face.landmarks.keys) {
      landmarks[landmark] = face.landmarks[landmark]?.position;
    }
    
    return landmarks;
  }
}