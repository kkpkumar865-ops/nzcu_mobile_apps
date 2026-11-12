import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';

class CustomCameraScreen extends StatefulWidget {
  const CustomCameraScreen({super.key});

  @override
  State<CustomCameraScreen> createState() => _CustomCameraScreenState();
}

class _CustomCameraScreenState extends State<CustomCameraScreen> {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];

  int _selectedCameraIndex = 0;

  bool _isInitialized = false;
  bool _isInitializing = false;
  bool _isCapturing = false;
  bool _hasError = false;

  FlashMode _flashMode = FlashMode.off;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  // Initialize available cameras

  Future<void> _initializeCamera() async {
    if (_isInitializing) return;

    _isInitializing = true;

    try {
      _cameras = await availableCameras();

      if (_cameras.isEmpty) {
        throw CameraException(
          'NoCameraAvailable',
          'No camera found on this device.',
        );
      }

      await _setupController();
    } catch (e, stackTrace) {
      AppLogger.d(
        '[CustomCameraScreen] Camera initialization failed: $e\n$stackTrace',
      );

      if (mounted) {
        setState(() {
          _hasError = true;
          _isInitialized = false;
        });
      }
    } finally {
      _isInitializing = false;
    }
  }

  // Setup camera controller

  Future<void> _setupController() async {
    if (_cameras.isEmpty || _selectedCameraIndex >= _cameras.length) {
      return;
    }

    final previousController = _controller;
    _controller = null;

    if (previousController != null) {
      await previousController.dispose();
    }

    if (!mounted) return;

    final controller = CameraController(
      _cameras[_selectedCameraIndex],
      ResolutionPreset.medium,
      enableAudio: false,
    );

    _controller = controller;

    try {
      await controller.initialize();

      if (!mounted || _controller != controller) {
        await controller.dispose();
        return;
      }

      await controller.setFlashMode(_flashMode);

      if (!mounted || _controller != controller) return;

      setState(() {
        _isInitialized = true;
        _hasError = false;
      });
    } catch (e, stackTrace) {
      AppLogger.d('[CustomCameraScreen] Camera setup failed: $e\n$stackTrace');

      if (identical(_controller, controller)) {
        _controller = null;
      }

      await controller.dispose();

      if (mounted) {
        setState(() {
          _isInitialized = false;
          _hasError = true;
        });
      }
    }
  }

  // Switch flash mode

  Future<void> _toggleFlash() async {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized || _isCapturing) {
      return;
    }

    final newFlashMode = _flashMode == FlashMode.off
        ? FlashMode.torch
        : FlashMode.off;

    try {
      await controller.setFlashMode(newFlashMode);

      if (!mounted) return;

      setState(() {
        _flashMode = newFlashMode;
      });
    } catch (e) {
      AppLogger.d('[CustomCameraScreen] Flash mode failed: $e');
    }
  }

  // Switch camera

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _isInitializing || _isCapturing) {
      return;
    }

    setState(() {
      _isInitialized = false;
      _isInitializing = true;
      _hasError = false;
      _flashMode = FlashMode.off;
      _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    });

    try {
      await _setupController();
    } finally {
      _isInitializing = false;
    }
  }

  // Capture image

  Future<void> _takePicture() async {
    final controller = _controller;

    if (controller == null ||
        !controller.value.isInitialized ||
        _isCapturing ||
        controller.value.isTakingPicture) {
      return;
    }

    setState(() {
      _isCapturing = true;
    });

    try {
      final XFile image = await controller.takePicture();

      if (!mounted) return;

      Navigator.pop(context, File(image.path));
    } catch (e, stackTrace) {
      AppLogger.d('[CustomCameraScreen] Image capture failed: $e\n$stackTrace');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to capture image. Please try again.'),
          ),
        );
      }
    } finally {
      _isCapturing = false;
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    _controller = null;

    if (controller != null) {
      controller.dispose();
    }

    super.dispose();
  }

  // Build camera controls

  Widget _buildTopButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.black.withOpacity(0.4),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (_hasError) {
      return const Center(
        child: Text(
          'Unable to open camera.\nPlease check camera permission.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 15),
        ),
      );
    }

    if (!_isInitialized || _controller == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.white),
      );
    }

    return Center(child: CameraPreview(_controller!));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: _buildCameraPreview()),

          // Top controls
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildTopButton(
                  icon: Icons.close,
                  onTap: () => Navigator.pop(context),
                ),
                _buildTopButton(
                  icon: _flashMode == FlashMode.torch
                      ? Icons.flash_on
                      : Icons.flash_off,
                  onTap: _toggleFlash,
                ),
              ],
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const SizedBox(width: 60),

                    // Capture button
                    GestureDetector(
                      onTap: _isInitialized && !_isCapturing
                          ? _takePicture
                          : null,
                      child: Container(
                        height: 80,
                        width: 80,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: _isCapturing
                              ? const Padding(
                                  padding: EdgeInsets.all(20),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),

                    // Switch camera button
                    _buildTopButton(
                      icon: Icons.flip_camera_ios,
                      onTap: _switchCamera,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                AppFonts.textPoppins(
                  context,
                  'Tap to capture',
                  14,
                  FontWeight.w400,
                  Colors.white.withOpacity(0.7),
                  TextAlign.center,
                  TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
