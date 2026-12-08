
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

import 'gesture_record2_screen.dart';
import 'gesture_selesai_record_screen.dart';

class GestureRecordScreen extends StatefulWidget {
  const GestureRecordScreen({super.key});

  @override
  State<GestureRecordScreen> createState() =>
      _GestureRecordScreenState();
}

class _GestureRecordScreenState extends State<GestureRecordScreen> {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];

  bool _isCameraReady = false;
  bool _isRecording = false;
  bool _hasRecorded = false;
  bool _isFlashOn = false;
  bool _isProcessing = false;

  int _selectedCamera = 0;

  String? _cameraError;
  String? _videoPath;

  static const Color primaryBlue = Color(0xFF0076CC);

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        if (!mounted) return;
        setState(() => _cameraError = "Kamera tidak ditemukan");
        return;
      }

      _cameras = cameras;

      final frontCameraIndex = cameras.indexWhere(
        (camera) =>
            camera.lensDirection == CameraLensDirection.front,
      );

      _selectedCamera = frontCameraIndex >= 0 ? frontCameraIndex : 0;

      await _setupCamera(cameras[_selectedCamera]);
    } catch (e) {
      debugPrint("Camera initialization error: $e");
      if (!mounted) return;
      setState(() => _cameraError = "Tidak dapat mengakses kamera");
    }
  }

  Future<void> _setupCamera(CameraDescription camera) async {
    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    _cameraController = controller;
    await controller.initialize();

    if (!mounted) {
      await controller.dispose();
      return;
    }

    setState(() {
      _isCameraReady = true;
      _cameraError = null;
      _isFlashOn = false;
    });
  }

  Future<void> _openRecordingPage() async {
    final controller = _cameraController;

    if (controller == null ||
        !controller.value.isInitialized ||
        _isRecording ||
        _isProcessing ||
        _hasRecorded) {
      return;
    }

    setState(() => _isProcessing = true);

    try {
      await controller.startVideoRecording();

      if (!mounted) {
        await controller.stopVideoRecording();
        return;
      }

      setState(() => _isRecording = true);

      final videoPath = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (context) => GestureRecord2Screen(
            cameraController: controller,
          ),
        ),
      );

      if (!mounted) return;

      setState(() {
        _isRecording = false;
        _hasRecorded = videoPath != null;
        _videoPath = videoPath;
      });
    } catch (e) {
      debugPrint("Open recording page error: $e");

      if (!mounted) return;

      if (controller.value.isRecordingVideo) {
        try {
          await controller.stopVideoRecording();
        } catch (stopError) {
          debugPrint("Stop recording error: $stopError");
        }
      }

      setState(() => _isRecording = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Gagal membuka halaman rekaman"),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 ||
        _isRecording ||
        _hasRecorded ||
        _isProcessing) {
      return;
    }

    setState(() => _isCameraReady = false);

    final oldController = _cameraController;
    _cameraController = null;

    if (oldController != null) {
      await oldController.dispose();
    }

    _selectedCamera = (_selectedCamera + 1) % _cameras.length;

    try {
      await _setupCamera(_cameras[_selectedCamera]);
    } catch (e) {
      debugPrint("Switch camera error: $e");
      if (!mounted) return;
      setState(() => _cameraError = "Gagal mengganti kamera");
    }
  }

  Future<void> _toggleFlash() async {
    final controller = _cameraController;

    if (controller == null ||
        !controller.value.isInitialized ||
        _isRecording ||
        _hasRecorded ||
        _isProcessing) {
      return;
    }

    try {
      final newFlashState = !_isFlashOn;

      await controller.setFlashMode(
        newFlashState ? FlashMode.torch : FlashMode.off,
      );

      if (!mounted) return;
      setState(() => _isFlashOn = newFlashState);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Flash tidak tersedia pada kamera ini"),
        ),
      );
    }
  }

  Future<void> _deleteRecording() async {
    if (!_hasRecorded || _videoPath == null || _isProcessing) {
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final file = File(_videoPath!);

      if (await file.exists()) {
        await file.delete();
      }

      if (!mounted) return;

      setState(() {
        _hasRecorded = false;
        _videoPath = null;
      });
    } catch (e) {
      debugPrint("Delete recording error: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Gagal menghapus hasil rekaman"),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _confirmRecording() async {
    if (!_hasRecorded || _videoPath == null || _isProcessing) {
      return;
    }

    setState(() => _isProcessing = true);

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GestureSelesaiRecordScreen(
            videoPath: _videoPath!,
          ),
        ),
      );
    } catch (e) {
      debugPrint("Open selesai record error: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Gagal membuka halaman selesai rekaman"),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _backToAddGesture() async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    final controller = _cameraController;
    _cameraController = null;

    if (controller != null) {
      try {
        if (controller.value.isRecordingVideo) {
          await controller.stopVideoRecording();
        }
        await controller.dispose();
      } catch (e) {
        debugPrint("Close camera error: $e");
      }
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

 Widget _buildBottomControls() {
  return Positioned.fill(
    child: Stack(
      children: [
        // Tombol record - posisi tengah
        if (!_hasRecorded)
          Positioned(
            bottom: 22,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: _isCameraReady && !_isProcessing
                    ? _openRecordingPage
                    : null,
                child: Opacity(
                  opacity: _isCameraReady ? 1 : 0.5,
                  child: Image.asset(
                    'assets/images/record.png',
                    width: 100,
                    height: 100,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),

        // Tombol hapus - posisi kiri
        if (_hasRecorded)
          Positioned(
             bottom: 5,
              left: 10,
            child: GestureDetector(
              onTap: _isProcessing ? null : _deleteRecording,
              child: Opacity(
                opacity: _isProcessing ? 0.5 : 1,
                child: Image.asset(
                  'assets/images/hapus.png',
                  width: 100,
                  height: 100,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

        // Tombol centang - tepat di tengah
        if (_hasRecorded)
          Positioned(
            bottom: 25,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: _isProcessing ? null : _confirmRecording,
                child: Opacity(
                  opacity: _isProcessing ? 0.5 : 1,
                  child: Image.asset(
                    'assets/images/centang.png',
                    width: 70,
                    height: 70,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryBlue,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 64,
              width: double.infinity,
              color: primaryBlue,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: _backToAddGesture,
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.black,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(child: _buildCameraPreview()),

                    Positioned(
                      top: 12,
                      right: 12,
                      child: GestureDetector(
                        onTap: _isCameraReady &&
                                _cameras.length > 1 &&
                                !_isRecording &&
                                !_hasRecorded &&
                                !_isProcessing
                            ? _switchCamera
                            : null,
                        child: Opacity(
                          opacity: _isCameraReady ? 1 : 0.45,
                          child: Image.asset(
                            'assets/images/putar.png',
                            width: 58,
                            height: 58,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),

                    Positioned(
                      top: 91,
                      right: 12,
                      child: GestureDetector(
                        onTap: _isCameraReady &&
                                !_isRecording &&
                                !_hasRecorded &&
                                !_isProcessing
                            ? _toggleFlash
                            : null,
                        child: Opacity(
                          opacity: _isCameraReady ? 1 : 0.45,
                          child: Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.35),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _isFlashOn ? Icons.flash_on : Icons.flash_off,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ),

                    if (_isRecording)
                      const Positioned(
                        top: 20,
                        left: 20,
                        child: Row(
                          children: [
                            Icon(
                              Icons.circle,
                              color: Color.fromARGB(255, 252, 18, 1),
                              size: 12,
                            ),
                            SizedBox(width: 7),
                            Text(
                              "REC",
                              style: TextStyle(
                                color: Color.fromARGB(255, 255, 17, 0),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                    _buildBottomControls(),

                    if (_isProcessing)
                      const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (_cameraError != null) {
      return Center(
        child: Text(
          _cameraError!,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      );
    }

    final controller = _cameraController;

    if (!_isCameraReady ||
        controller == null ||
        !controller.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return SizedBox.expand(
      child: ClipRect(
        child: Transform.scale(
          scaleY: 1.40,
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: controller.value.previewSize!.height,
              height: controller.value.previewSize!.width,
              child: CameraPreview(controller),
            ),
          ),
        ),
      ),
    );
  }
}
