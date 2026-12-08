
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class GestureRecord2Screen extends StatefulWidget {
  final CameraController cameraController;

  const GestureRecord2Screen({
    super.key,
    required this.cameraController,
  });

  @override
  State<GestureRecord2Screen> createState() =>
      _GestureRecord2ScreenState();
}

class _GestureRecord2ScreenState extends State<GestureRecord2Screen> {
  bool _isProcessing = false;

  static const Color primaryBlue = Color(0xFF0076CC);

  Future<void> _cancelRecording() async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      final video =
          await widget.cameraController.stopVideoRecording();

      final file = File(video.path);

      if (await file.exists()) {
        await file.delete();
      }

      if (!mounted) return;
      Navigator.pop(context, null);
    } catch (e) {
      debugPrint('Cancel recording error: $e');

      if (!mounted) return;
      Navigator.pop(context, null);
    }
  }

  Future<void> _confirmRecording() async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      final video =
          await widget.cameraController.stopVideoRecording();

      if (!mounted) return;

      Navigator.pop(context, video.path);
    } catch (e) {
      debugPrint('Confirm recording error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan rekaman'),
        ),
      );

      setState(() => _isProcessing = false);
    }
  }

  Future<void> _backToPreviousPage() async {
    await _cancelRecording();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.cameraController;

    return PopScope(
      canPop: false,
      child: Scaffold(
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
                    onTap: _isProcessing ? null : _backToPreviousPage,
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
                      if (controller.value.isInitialized)
                        Positioned.fill(
                          child: _buildCameraPreview(controller),
                        ),

                      const Positioned(
                        top: 20,
                        left: 20,
                        child: Row(
                          children: [
                            Icon(
                              Icons.circle,
                              color: Colors.red,
                              size: 12,
                            ),
                            SizedBox(width: 7),
                            Text(
                              'REC',
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                     
                      // Tombol hapus 
                      Positioned(
                        bottom: 5,
                        left: 10,
                        child: GestureDetector(
                          onTap: _isProcessing ? null : _cancelRecording,
                          child: Opacity(
                            opacity: _isProcessing ? 0.5 : 1,
                            child: Image.asset(
                              'assets/images/hapus.png',
                              width: 120,
                              height: 120,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),

                      // Tombol centang 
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

                      if (_isProcessing)
                        Container(
                          color: Colors.black26,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraPreview(CameraController controller) {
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
