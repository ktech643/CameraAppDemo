import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../providers/app_providers.dart';
import '../../widgets/round_icon_button.dart';
import 'widgets/face_overlay.dart';

class CameraScreen extends ConsumerStatefulWidget {
	const CameraScreen({super.key});

	@override
	ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> with WidgetsBindingObserver {
	double _currentZoom = 1.0;
	bool _isRecording = false;
	bool _permissionsGranted = false;

	@override
	void initState() {
		super.initState();
		WidgetsBinding.instance.addObserver(this);
		_init();
	}

	Future<void> _init() async {
		await _ensurePermissions();
		if (!mounted) return;
		if (_permissionsGranted) {
			await ref.read(cameraServiceProvider).initialize();
			final controller = ref.read(cameraServiceProvider).controller;
			if (controller != null) {
				_currentZoom = controller.value.zoomLevel;
			}
			setState(() {});
		}
	}

	Future<void> _ensurePermissions() async {
		final statuses = await [Permission.camera, Permission.microphone, Permission.storage].request();
		_permissionsGranted = statuses.values.every((s) => s.isGranted);
	}

	@override
	void dispose() {
		WidgetsBinding.instance.removeObserver(this);
		ref.read(cameraServiceProvider).dispose();
		super.dispose();
	}

	@override
	void didChangeAppLifecycleState(AppLifecycleState state) {
		final controller = ref.read(cameraServiceProvider).controller;
		if (controller == null || !controller.value.isInitialized) {
			return;
		}
		if (state == AppLifecycleState.inactive) {
			controller.dispose();
		} else if (state == AppLifecycleState.resumed) {
			ref.read(cameraServiceProvider).initialize();
		}
	}

	Future<void> _onTapDown(TapDownDetails details, BoxConstraints constraints) async {
		final controller = ref.read(cameraServiceProvider).controller;
		if (controller == null || !controller.value.isInitialized) return;
		final RenderBox box = context.findRenderObject() as RenderBox;
		final Offset localPoint = box.globalToLocal(details.globalPosition);
		final double xp = localPoint.dx / constraints.maxWidth;
		final double yp = localPoint.dy / constraints.maxHeight;
		await ref.read(cameraServiceProvider).setFocusPoint(Offset(xp, yp));
	}

	Future<void> _onScaleUpdate(ScaleUpdateDetails details) async {
		final CameraService svc = ref.read(cameraServiceProvider);
		final CameraController? controller = svc.controller;
		if (controller == null || !controller.value.isInitialized) return;
		final double nextZoom = (_currentZoom * details.scale).clamp(svc.minZoom, svc.maxZoom);
		await svc.setZoomLevel(nextZoom);
	}

	void _onScaleEnd(ScaleEndDetails details) async {
		final controller = ref.read(cameraServiceProvider).controller;
		if (controller == null || !controller.value.isInitialized) return;
		setState(() {
			_currentZoom = controller.value.zoomLevel;
		});
	}

	Future<void> _capturePhoto() async {
		final service = ref.read(cameraServiceProvider);
		final XFile? file = await service.takePicture();
		if (file == null) return;
		final Directory dir = await getTemporaryDirectory();
		final String target = p.join(dir.path, 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg');
		await File(file.path).copy(target);
		if (!mounted) return;
		ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Photo captured')));
	}

	Future<void> _toggleVideo() async {
		final service = ref.read(cameraServiceProvider);
		if (_isRecording) {
			final XFile? file = await service.stopVideoRecording();
			setState(() => _isRecording = false);
			if (file != null) {
				final Directory dir = await getTemporaryDirectory();
				final String target = p.join(dir.path, 'video_${DateTime.now().millisecondsSinceEpoch}.mp4');
				await File(file.path).copy(target);
				if (!mounted) return;
				ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Video saved')));
			}
		} else {
			await service.startVideoRecording();
			setState(() => _isRecording = true);
		}
	}

	Future<void> _toggleFlash() async {
		final CameraService svc = ref.read(cameraServiceProvider);
		final FlashMode next = switch (svc.flashMode) {
			FlashMode.off => FlashMode.auto,
			FlashMode.auto => FlashMode.always,
			FlashMode.always => FlashMode.torch,
			FlashMode.torch => FlashMode.off,
		};
		await svc.setFlashMode(next);
		setState(() {});
	}

	Future<void> _switchCamera() async {
		await ref.read(cameraServiceProvider).switchCamera();
		setState(() {});
	}

	@override
	Widget build(BuildContext context) {
		final CameraController? controller = ref.watch(cameraServiceProvider).controller;

		return Scaffold(
			body: _permissionsGranted
					? (controller == null || !controller.value.isInitialized)
							? const Center(child: CircularProgressIndicator())
							: LayoutBuilder(
									builder: (context, constraints) {
										return GestureDetector(
											onTapDown: (d) => _onTapDown(d, constraints),
											onScaleUpdate: _onScaleUpdate,
											onScaleEnd: _onScaleEnd,
											child: Stack(
													fit: StackFit.expand,
													children: [
														CameraPreview(controller),
														const FaceOverlay(),
														Positioned(
															right: 16,
															top: 48,
															child: Column(
																children: [
																	RoundIconButton(icon: _flashIcon(ref.read(cameraServiceProvider).flashMode), onPressed: _toggleFlash),
																	const SizedBox(height: 12),
																	RoundIconButton(icon: Icons.cameraswitch, onPressed: _switchCamera),
																],
															),
														Positioned(
															bottom: 36,
															left: 0,
															right: 0,
															child: Row(
																mainAxisAlignment: MainAxisAlignment.center,
																children: [
																	GestureDetector(
																		onLongPress: _toggleVideo,
																		onLongPressUp: _toggleVideo,
																		onTap: _capturePhoto,
																		child: Container(
																			width: 80,
																			height: 80,
																			decoration: BoxDecoration(
																				shape: BoxShape.circle,
																				border: Border.all(color: _isRecording ? Colors.red : Colors.white, width: 5),
																			),
																		),
																	),
															],
														),
												],
											),
										);
								},
							)
					: _PermissionsView(onRequest: () async {
						await _ensurePermissions();
						if (mounted) setState(() {});
					}),
		);
	}

	IconData _flashIcon(FlashMode mode) {
		return switch (mode) {
			FlashMode.off => Icons.flash_off,
			FlashMode.auto => Icons.flash_auto,
			FlashMode.always => Icons.flash_on,
			FlashMode.torch => Icons.highlight,
		};
	}
}

class _PermissionsView extends StatelessWidget {
	final Future<void> Function() onRequest;
	const _PermissionsView({required this.onRequest});

	@override
	Widget build(BuildContext context) {
		return Container(
			color: Colors.black,
			child: Center(
				child: Column(
					mainAxisSize: MainAxisSize.min,
					children: [
						const Text('Camera & mic permissions needed', style: TextStyle(color: Colors.white)),
						const SizedBox(height: 16),
						ElevatedButton(onPressed: onRequest, child: const Text('Grant Permissions')),
					],
				),
			),
		);
	}
}