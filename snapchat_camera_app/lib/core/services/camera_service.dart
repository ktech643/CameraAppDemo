import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class CameraService {
  static CameraController? _controller;
  static List<CameraDescription>? _cameras;
  static int _selectedCameraIndex = 0;
  static bool _isInitialized = false;
  static bool _isRecording = false;
  
  static const _uuid = Uuid();

  // Initialize cameras
  static Future<void> initializeCameras() async {
    try {
      _cameras = await availableCameras();
      if (_cameras!.isNotEmpty) {
        await _initializeController(_selectedCameraIndex);
      }
    } catch (e) {
      print('Error initializing cameras: $e');
      rethrow;
    }
  }

  // Initialize camera controller
  static Future<void> _initializeController(int cameraIndex) async {
    if (_cameras == null || _cameras!.isEmpty) return;

    // Dispose previous controller
    await _controller?.dispose();

    _controller = CameraController(
      _cameras![cameraIndex],
      ResolutionPreset.high,
      enableAudio: true,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await _controller!.initialize();
      _isInitialized = true;
    } catch (e) {
      print('Error initializing camera controller: $e');
      _isInitialized = false;
      rethrow;
    }
  }

  // Getters
  static CameraController? get controller => _controller;
  static bool get isInitialized => _isInitialized;
  static bool get isRecording => _isRecording;
  static List<CameraDescription>? get cameras => _cameras;
  static int get selectedCameraIndex => _selectedCameraIndex;

  // Switch camera (front/back)
  static Future<void> switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) return;

    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras!.length;
    await _initializeController(_selectedCameraIndex);
  }

  // Take picture
  static Future<String?> takePicture() async {
    if (!_isInitialized || _controller == null) return null;

    try {
      final directory = await getTemporaryDirectory();
      final fileName = '${_uuid.v4()}.jpg';
      final filePath = '${directory.path}/$fileName';

      final XFile picture = await _controller!.takePicture();
      await picture.saveTo(filePath);
      
      return filePath;
    } catch (e) {
      print('Error taking picture: $e');
      return null;
    }
  }

  // Start video recording
  static Future<void> startVideoRecording() async {
    if (!_isInitialized || _controller == null || _isRecording) return;

    try {
      await _controller!.startVideoRecording();
      _isRecording = true;
    } catch (e) {
      print('Error starting video recording: $e');
      rethrow;
    }
  }

  // Stop video recording
  static Future<String?> stopVideoRecording() async {
    if (!_isInitialized || _controller == null || !_isRecording) return null;

    try {
      final XFile videoFile = await _controller!.stopVideoRecording();
      _isRecording = false;
      
      final directory = await getTemporaryDirectory();
      final fileName = '${_uuid.v4()}.mp4';
      final filePath = '${directory.path}/$fileName';
      
      await videoFile.saveTo(filePath);
      return filePath;
    } catch (e) {
      print('Error stopping video recording: $e');
      _isRecording = false;
      return null;
    }
  }

  // Set flash mode
  static Future<void> setFlashMode(FlashMode flashMode) async {
    if (!_isInitialized || _controller == null) return;

    try {
      await _controller!.setFlashMode(flashMode);
    } catch (e) {
      print('Error setting flash mode: $e');
    }
  }

  // Set focus point
  static Future<void> setFocusPoint(Offset point) async {
    if (!_isInitialized || _controller == null) return;

    try {
      await _controller!.setFocusPoint(point);
      await _controller!.setExposurePoint(point);
    } catch (e) {
      print('Error setting focus point: $e');
    }
  }

  // Set zoom level
  static Future<void> setZoomLevel(double zoom) async {
    if (!_isInitialized || _controller == null) return;

    try {
      final maxZoom = await _controller!.getMaxZoomLevel();
      final minZoom = await _controller!.getMinZoomLevel();
      
      final clampedZoom = zoom.clamp(minZoom, maxZoom);
      await _controller!.setZoomLevel(clampedZoom);
    } catch (e) {
      print('Error setting zoom level: $e');
    }
  }

  // Get current zoom level
  static Future<double> getCurrentZoomLevel() async {
    if (!_isInitialized || _controller == null) return 1.0;

    try {
      return await _controller!.getMaxZoomLevel();
    } catch (e) {
      return 1.0;
    }
  }

  // Get max zoom level
  static Future<double> getMaxZoomLevel() async {
    if (!_isInitialized || _controller == null) return 1.0;

    try {
      return await _controller!.getMaxZoomLevel();
    } catch (e) {
      return 1.0;
    }
  }

  // Get min zoom level
  static Future<double> getMinZoomLevel() async {
    if (!_isInitialized || _controller == null) return 1.0;

    try {
      return await _controller!.getMinZoomLevel();
    } catch (e) {
      return 1.0;
    }
  }

  // Dispose camera
  static Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
    _isInitialized = false;
    _isRecording = false;
  }

  // Check if front camera is selected
  static bool get isFrontCamera {
    if (_cameras == null || _cameras!.isEmpty) return false;
    return _cameras![_selectedCameraIndex].lensDirection == CameraLensDirection.front;
  }

  // Check if back camera is selected
  static bool get isBackCamera {
    if (_cameras == null || _cameras!.isEmpty) return false;
    return _cameras![_selectedCameraIndex].lensDirection == CameraLensDirection.back;
  }
}