import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import '../../providers/camera_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/camera_controls.dart';
import '../../widgets/snap_preview.dart';
import '../../core/services/permission_service.dart';
import '../auth/auth_screen.dart';

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen>
    with WidgetsBindingObserver {
  bool _isPermissionGranted = false;
  String? _capturedMediaPath;
  bool _isRecording = false;
  double _currentZoom = 1.0;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cameraController = ref.read(cameraControllerProvider);
    
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    // Check permissions
    final hasPermissions = await PermissionService.hasAllRequiredPermissions();
    if (!hasPermissions) {
      final permissions = await PermissionService.requestAllPermissions();
      final cameraGranted = permissions[Permission.camera] ?? false;
      final micGranted = permissions[Permission.microphone] ?? false;
      
      if (!cameraGranted || !micGranted) {
        _showPermissionDialog();
        return;
      }
    }

    setState(() {
      _isPermissionGranted = true;
    });

    // Initialize camera
    await ref.read(cameraProvider.notifier).initializeCamera();
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Permissions Required'),
        content: const Text(
          'Camera and microphone permissions are required to use this app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              PermissionService.openAppSettings();
            },
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _takePicture() async {
    final filePath = await ref.read(cameraProvider.notifier).takePicture();
    if (filePath != null) {
      setState(() {
        _capturedMediaPath = filePath;
      });
    }
  }

  Future<void> _startRecording() async {
    await ref.read(cameraProvider.notifier).startRecording();
    setState(() {
      _isRecording = true;
    });
  }

  Future<void> _stopRecording() async {
    final filePath = await ref.read(cameraProvider.notifier).stopRecording();
    if (filePath != null) {
      setState(() {
        _capturedMediaPath = filePath;
        _isRecording = false;
      });
    }
  }

  void _onTapToFocus(TapDownDetails details) {
    final cameraController = ref.read(cameraControllerProvider);
    if (cameraController != null && cameraController.value.isInitialized) {
      final renderBox = context.findRenderObject() as RenderBox;
      final localPosition = renderBox.globalToLocal(details.globalPosition);
      final cameraSize = cameraController.value.previewSize!;
      final screenSize = MediaQuery.of(context).size;
      
      final x = localPosition.dx / screenSize.width;
      final y = localPosition.dy / screenSize.height;
      
      ref.read(cameraProvider.notifier).setFocus(Offset(x, y));
      
      _showFocusIndicator(localPosition);
    }
  }

  void _showFocusIndicator(Offset position) {
    // Show focus indicator animation
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      barrierDismissible: true,
      builder: (context) => Stack(
        children: [
          Positioned(
            left: position.dx - 25,
            top: position.dy - 25,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(25),
              ),
            ),
          ),
        ],
      ),
    );
    
    // Auto dismiss after 1 second
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final newZoom = _currentZoom * details.scale;
    ref.read(cameraProvider.notifier).setZoom(newZoom);
  }

  void _onScaleEnd(ScaleEndDetails details) {
    final cameraState = ref.read(cameraProvider);
    setState(() {
      _currentZoom = cameraState.currentZoom;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final cameraState = ref.watch(cameraProvider);
    final cameraController = ref.watch(cameraControllerProvider);

    // Show auth screen if not authenticated
    if (!authState.isAuthenticated) {
      return const AuthScreen();
    }

    // Show loading if camera is not ready
    if (!_isPermissionGranted || !cameraState.isInitialized || cameraController == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    // Show captured media preview
    if (_capturedMediaPath != null) {
      return SnapPreview(
        mediaPath: _capturedMediaPath!,
        onRetake: () => setState(() => _capturedMediaPath = null),
        onSend: (receiverId, caption) {
          // Handle sending snap
          setState(() => _capturedMediaPath = null);
        },
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          Positioned.fill(
            child: GestureDetector(
              onTapDown: _onTapToFocus,
              onScaleUpdate: _onScaleUpdate,
              onScaleEnd: _onScaleEnd,
              child: CameraPreview(cameraController),
            ),
          ),
          
          // Error message
          if (cameraState.error != null)
            Positioned(
              top: 100,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  cameraState.error!,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          
          // Camera controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CameraControls(
              isRecording: _isRecording,
              isFrontCamera: cameraState.isFrontCamera,
              flashMode: cameraState.flashMode,
              currentZoom: cameraState.currentZoom,
              maxZoom: cameraState.maxZoom,
              minZoom: cameraState.minZoom,
              onTakePicture: _takePicture,
              onStartRecording: _startRecording,
              onStopRecording: _stopRecording,
              onSwitchCamera: () => ref.read(cameraProvider.notifier).switchCamera(),
              onToggleFlash: () => ref.read(cameraProvider.notifier).toggleFlash(),
              onZoomChanged: (zoom) => ref.read(cameraProvider.notifier).setZoom(zoom),
            ),
          ),
          
          // Top bar with user info and settings
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // User avatar
                    GestureDetector(
                      onTap: () {
                        // Navigate to profile
                      },
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white,
                        child: Text(
                          authState.userModel?.displayName?.substring(0, 1).toUpperCase() ?? 'U',
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    
                    // App title
                    const Text(
                      'SnapCamera',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    // Friends/Chat button
                    IconButton(
                      onPressed: () {
                        // Navigate to friends/chat
                      },
                      icon: const Icon(
                        Icons.chat_bubble_outline,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}