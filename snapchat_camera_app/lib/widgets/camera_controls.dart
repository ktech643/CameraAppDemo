import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class CameraControls extends StatefulWidget {
  final bool isRecording;
  final bool isFrontCamera;
  final FlashMode flashMode;
  final double currentZoom;
  final double maxZoom;
  final double minZoom;
  final VoidCallback onTakePicture;
  final VoidCallback onStartRecording;
  final VoidCallback onStopRecording;
  final VoidCallback onSwitchCamera;
  final VoidCallback onToggleFlash;
  final Function(double) onZoomChanged;

  const CameraControls({
    super.key,
    required this.isRecording,
    required this.isFrontCamera,
    required this.flashMode,
    required this.currentZoom,
    required this.maxZoom,
    required this.minZoom,
    required this.onTakePicture,
    required this.onStartRecording,
    required this.onStopRecording,
    required this.onSwitchCamera,
    required this.onToggleFlash,
    required this.onZoomChanged,
  });

  @override
  State<CameraControls> createState() => _CameraControlsState();
}

class _CameraControlsState extends State<CameraControls> {
  bool _isLongPressing = false;
  
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.7),
          ],
        ),
      ),
      child: Column(
        children: [
          // Zoom slider
          if (widget.maxZoom > widget.minZoom)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Row(
                children: [
                  Text(
                    '${widget.minZoom.toStringAsFixed(1)}x',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      value: widget.currentZoom,
                      min: widget.minZoom,
                      max: widget.maxZoom,
                      divisions: 10,
                      activeColor: Colors.yellow,
                      inactiveColor: Colors.white.withOpacity(0.3),
                      onChanged: widget.onZoomChanged,
                    ),
                  ),
                  Text(
                    '${widget.maxZoom.toStringAsFixed(1)}x',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          
          const Spacer(),
          
          // Main controls
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Flash toggle
                GestureDetector(
                  onTap: widget.onToggleFlash,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getFlashIcon(),
                      color: widget.flashMode != FlashMode.off 
                          ? Colors.yellow 
                          : Colors.white,
                      size: 24,
                    ),
                  ),
                ),
                
                // Capture button
                GestureDetector(
                  onTap: widget.isRecording ? null : widget.onTakePicture,
                  onLongPressStart: (_) {
                    if (!widget.isRecording) {
                      setState(() => _isLongPressing = true);
                      widget.onStartRecording();
                    }
                  },
                  onLongPressEnd: (_) {
                    if (widget.isRecording && _isLongPressing) {
                      setState(() => _isLongPressing = false);
                      widget.onStopRecording();
                    }
                  },
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: widget.isRecording ? Colors.red : Colors.transparent,
                        width: 4,
                      ),
                    ),
                    child: widget.isRecording
                        ? const Icon(
                            Icons.stop,
                            color: Colors.red,
                            size: 40,
                          )
                        : Container(
                            margin: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _isLongPressing ? Colors.red : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.black,
                                width: 2,
                              ),
                            ),
                          ),
                  ),
                ),
                
                // Camera switch
                GestureDetector(
                  onTap: widget.onSwitchCamera,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.flip_camera_ios,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Recording indicator
          if (widget.isRecording)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.circle,
                    color: Colors.white,
                    size: 12,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Recording...',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  IconData _getFlashIcon() {
    switch (widget.flashMode) {
      case FlashMode.off:
        return Icons.flash_off;
      case FlashMode.auto:
        return Icons.flash_auto;
      case FlashMode.always:
        return Icons.flash_on;
      case FlashMode.torch:
        return Icons.flashlight_on;
    }
  }
}