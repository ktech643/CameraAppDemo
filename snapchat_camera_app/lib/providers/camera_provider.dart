import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/camera_service.dart';

// Camera state
class CameraState {
  final bool isInitialized;
  final bool isRecording;
  final bool isFrontCamera;
  final double currentZoom;
  final double maxZoom;
  final double minZoom;
  final FlashMode flashMode;
  final String? error;

  const CameraState({
    this.isInitialized = false,
    this.isRecording = false,
    this.isFrontCamera = false,
    this.currentZoom = 1.0,
    this.maxZoom = 1.0,
    this.minZoom = 1.0,
    this.flashMode = FlashMode.off,
    this.error,
  });

  CameraState copyWith({
    bool? isInitialized,
    bool? isRecording,
    bool? isFrontCamera,
    double? currentZoom,
    double? maxZoom,
    double? minZoom,
    FlashMode? flashMode,
    String? error,
  }) {
    return CameraState(
      isInitialized: isInitialized ?? this.isInitialized,
      isRecording: isRecording ?? this.isRecording,
      isFrontCamera: isFrontCamera ?? this.isFrontCamera,
      currentZoom: currentZoom ?? this.currentZoom,
      maxZoom: maxZoom ?? this.maxZoom,
      minZoom: minZoom ?? this.minZoom,
      flashMode: flashMode ?? this.flashMode,
      error: error,
    );
  }
}

// Camera provider
class CameraNotifier extends StateNotifier<CameraState> {
  CameraNotifier() : super(const CameraState());

  Future<void> initializeCamera() async {
    try {
      await CameraService.initializeCameras();
      
      final maxZoom = await CameraService.getMaxZoomLevel();
      final minZoom = await CameraService.getMinZoomLevel();
      
      state = state.copyWith(
        isInitialized: CameraService.isInitialized,
        isFrontCamera: CameraService.isFrontCamera,
        maxZoom: maxZoom,
        minZoom: minZoom,
        currentZoom: minZoom,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to initialize camera: $e',
        isInitialized: false,
      );
    }
  }

  Future<void> switchCamera() async {
    try {
      await CameraService.switchCamera();
      
      final maxZoom = await CameraService.getMaxZoomLevel();
      final minZoom = await CameraService.getMinZoomLevel();
      
      state = state.copyWith(
        isFrontCamera: CameraService.isFrontCamera,
        maxZoom: maxZoom,
        minZoom: minZoom,
        currentZoom: minZoom,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(error: 'Failed to switch camera: $e');
    }
  }

  Future<String?> takePicture() async {
    try {
      final filePath = await CameraService.takePicture();
      state = state.copyWith(error: null);
      return filePath;
    } catch (e) {
      state = state.copyWith(error: 'Failed to take picture: $e');
      return null;
    }
  }

  Future<void> startRecording() async {
    try {
      await CameraService.startVideoRecording();
      state = state.copyWith(
        isRecording: true,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(error: 'Failed to start recording: $e');
    }
  }

  Future<String?> stopRecording() async {
    try {
      final filePath = await CameraService.stopVideoRecording();
      state = state.copyWith(
        isRecording: false,
        error: null,
      );
      return filePath;
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to stop recording: $e',
        isRecording: false,
      );
      return null;
    }
  }

  Future<void> setZoom(double zoom) async {
    final clampedZoom = zoom.clamp(state.minZoom, state.maxZoom);
    await CameraService.setZoomLevel(clampedZoom);
    state = state.copyWith(currentZoom: clampedZoom);
  }

  Future<void> setFocus(Offset point) async {
    await CameraService.setFocusPoint(point);
  }

  Future<void> toggleFlash() async {
    final newFlashMode = state.flashMode == FlashMode.off 
        ? FlashMode.auto 
        : state.flashMode == FlashMode.auto 
            ? FlashMode.always 
            : FlashMode.off;
    
    await CameraService.setFlashMode(newFlashMode);
    state = state.copyWith(flashMode: newFlashMode);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  @override
  void dispose() {
    CameraService.dispose();
    super.dispose();
  }
}

final cameraProvider = StateNotifierProvider<CameraNotifier, CameraState>((ref) {
  return CameraNotifier();
});

// Camera controller provider
final cameraControllerProvider = Provider<CameraController?>((ref) {
  return CameraService.controller;
});