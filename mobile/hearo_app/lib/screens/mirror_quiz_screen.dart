import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:gif_view/gif_view.dart';
import 'mirror_result_screen.dart';

class MirrorQuizScreen extends StatefulWidget {
  const MirrorQuizScreen({super.key});

  @override
  State<MirrorQuizScreen> createState() => _MirrorQuizScreenState();
}

class _MirrorQuizScreenState extends State<MirrorQuizScreen> {
  CameraController? _cameraController;

  bool _isCameraReady = false;
  bool _isPaused = false;
  String? _cameraError;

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
        setState(() {
          _cameraError = "Kamera tidak ditemukan";
        });
        return;
      }

      final frontCamera = cameras.firstWhere(
        (camera) =>
            camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      _cameraController = controller;

      await controller.initialize();

      if (!mounted) return;

      setState(() {
        _isCameraReady = true;
      });
    } catch (e) {
      debugPrint("Camera initialization error: $e");

      if (!mounted) return;

      setState(() {
        _cameraError = "Tidak dapat mengakses kamera";
      });
    }
  }

  Future<void> _togglePause() async {
    if (_cameraController == null || !_isCameraReady) return;

    try {
      if (_isPaused) {
        await _cameraController!.resumePreview();
      } else {
        await _cameraController!.pausePreview();
      }

      if (!mounted) return;

      setState(() {
        _isPaused = !_isPaused;
      });
    } catch (e) {
      debugPrint("Camera pause error: $e");
    }
  }

  Future<void> _resetCamera() async {
    if (_cameraController == null || !_isCameraReady) return;

    try {
      await _cameraController!.dispose();

      if (!mounted) return;

      setState(() {
        _cameraController = null;
        _isCameraReady = false;
        _isPaused = false;
        _cameraError = null;
      });

      await _initializeCamera();
    } catch (e) {
      debugPrint("Camera reset error: $e");
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0076CC),
      body: SafeArea(
        child: Column(
          children: [
            /// HEADER
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 20,
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        "Mirror Practice",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 30),
                ],
              ),
            ),

            /// REFERENCE TEXT
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.only(left: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 2, 71, 123),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      color: Colors.cyanAccent,
                      size: 8,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'REFERENCE: "SELAMAT SIANG"',
                      style: TextStyle(
                        color: Colors.cyanAccent,
                        fontSize: 14,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// AREA UTAMA
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final avatarHeight =
                      constraints.maxHeight * (4 / 10);

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Column(
                        children: [
                          /// AREA AVATAR GIF
                          Expanded(
                            flex: 4,
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xff292929),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Center(
                                  child: Transform.translate(
                                    offset: const Offset(0, 20),
                                    child: Transform.scale(
                                      scale: 1.5,
                                      child: Image.asset(
                                        "assets/images/intermediate1.gif",
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          /// AREA KAMERA
                          Expanded(
                            flex: 6,
                            child: Stack(
                              children: [
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: _buildCameraPreview(),
                                  ),
                                ),

                                /// ACCURACY
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xff292929)
                                          .withOpacity(0.9),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "ACCURACY",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                          ),
                                        ),
                                        Text(
                                          "—%",
                                          style: TextStyle(
                                            color: Colors.cyanAccent,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                /// TRACKING
                                Positioned(
                                  top: 65,
                                  right: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xff292929)
                                          .withOpacity(0.9),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Row(
                                      children: [
                                        Icon(
                                          Icons.center_focus_strong,
                                          color: Colors.cyanAccent,
                                          size: 12,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          "TRACKING",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      /// TOMBOL RESET DAN PAUSE
                      Positioned(
                        top: avatarHeight - 24,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _circleButton(
                              icon: Icons.refresh,
                              onTap: _resetCamera,
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _togglePause,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xff0066C5),
                                  foregroundColor: Colors.white,
                                  shape: const StadiumBorder(),
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _isPaused
                                          ? Icons.play_arrow
                                          : Icons.pause,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _isPaused ? "RESUME" : "PAUSE",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            /// TOMBOL SELESAI
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 15,
              ),
              color: const Color(0xff102A43),
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MirrorResultScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff087EDA),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "Selesai latihan",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// CAMERA PREVIEW
  Widget _buildCameraPreview() {
    if (_cameraError != null) {
      return Center(
        child: Text(
          _cameraError!,
          style: const TextStyle(color: Colors.white),
        ),
      );
    }

    if (!_isCameraReady ||
        _cameraController == null ||
        !_cameraController!.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.white,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final previewSize = _cameraController!.value.previewSize!;

        return ClipRect(
          child: OverflowBox(
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: previewSize.height,
                height: previewSize.width,
                child: CameraPreview(_cameraController!),
              ),
            ),
          ),
        );
      },
    );
  }

  /// TOMBOL BULAT
  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 48,
      height: 48,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xff0066C5),
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
          elevation: 0,
        ),
        child: Icon(icon, size: 22),
      ),
    );
  }
}