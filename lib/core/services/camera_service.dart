import 'dart:async';

import 'package:camera/camera.dart';

class CameraService {
	CameraController? _controller;
	List<CameraDescription> _availableCameras = const [];
	FlashMode _flashMode = FlashMode.off;
	double _maxZoom = 1.0;
	double _minZoom = 1.0;

	CameraController? get controller => _controller;
	FlashMode get flashMode => _flashMode;
	double get maxZoom => _maxZoom;
	double get minZoom => _minZoom;

	Future<void> initialize() async {
		_availableCameras = await availableCameras();
		final CameraDescription back = _availableCameras.firstWhere(
				(c) => c.lensDirection == CameraLensDirection.back,
				orElse: () => _availableCameras.first,
			);
		await _createController(back);
	}

	Future<void> _createController(CameraDescription description) async {
		final CameraController controller = CameraController(
			description,
			ResolutionPreset.max,
			enableAudio: true,
			imageFormatGroup: ImageFormatGroup.yuv420,
		);
		await controller.initialize();
		_maxZoom = await controller.getMaxZoomLevel();
		_minZoom = await controller.getMinZoomLevel();
		_flashMode = await controller.getFlashMode();
		_controller?.dispose();
		_controller = controller;
	}

	Future<void> switchCamera() async {
		if (_availableCameras.isEmpty) {
			_availableCameras = await availableCameras();
		}
		final current = _controller?.description;
		final next = _availableCameras.firstWhere(
			(c) => c.lensDirection != current?.lensDirection,
			orElse: () => _availableCameras.first,
		);
		await _createController(next);
	}

	Future<void> setFlashMode(FlashMode mode) async {
		await _controller?.setFlashMode(mode);
		_flashMode = mode;
	}

	Future<XFile?> takePicture() async {
		if (!(_controller?.value.isInitialized ?? false)) return null;
		if (_controller!.value.isTakingPicture) return null;
		return _controller!.takePicture();
	}

	Future<void> startVideoRecording() async {
		if (!(_controller?.value.isInitialized ?? false)) return;
		if (_controller!.value.isRecordingVideo) return;
		await _controller!.startVideoRecording();
	}

	Future<XFile?> stopVideoRecording() async {
		if (!(_controller?.value.isInitialized ?? false)) return null;
		if (!_controller!.value.isRecordingVideo) return null;
		return _controller!.stopVideoRecording();
	}

	Future<void> setZoomLevel(double zoom) async {
		final double clamped = zoom.clamp(_minZoom, _maxZoom);
		await _controller?.setZoomLevel(clamped);
	}

	Future<void> setFocusPoint(Offset? point) async {
		try {
			await _controller?.setFocusPoint(point);
			await _controller?.setExposurePoint(point);
		} catch (_) {
			// Some platforms may not support manual points
		}
	}

	Future<void> dispose() async {
		await _controller?.dispose();
		_controller = null;
	}
}