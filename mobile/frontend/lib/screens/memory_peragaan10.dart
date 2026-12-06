import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'memory_practice_screen.dart';
import 'memory_soal10.dart';
import 'memory_selesai_screen.dart';

class MemoryPeragaan10 extends StatefulWidget {
  const MemoryPeragaan10({super.key});

  @override
  State<MemoryPeragaan10> createState() => _MemoryPeragaan10State();
}

class _MemoryPeragaan10State extends State<MemoryPeragaan10> {
  CameraController? _cameraController;

  bool _isCameraReady = false;
  String? _cameraError;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  // INISIALISASI KAMERA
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

      if (!mounted) {
        await controller.dispose();
        return;
      }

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

  // MENUTUP KAMERA SEBELUM PINDAH HALAMAN
  Future<void> _closeCamera() async {
    final controller = _cameraController;

    _cameraController = null;
    _isCameraReady = false;

    if (controller != null) {
      await controller.dispose();
    }
  }

  // KEMBALI KE MEMORY PRACTICE
  Future<void> _backToMemoryPractice() async {
    await _closeCamera();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const MemoryPracticeScreen(),
      ),
      (route) => false,
    );
  }

  // ULANGI KATA
  Future<void> _repeatWord() async {
    await _closeCamera();

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MemorySoal10(),
      ),
    );
  }

  // LANJUT KE Halaman BERIKUTNYA
  Future<void> _nextQuestion() async {
    await _closeCamera();

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MemorySelesaiScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF087BCB),

      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: _backToMemoryPractice,
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      "Memory Practice",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 32),
                ],
              ),
            ),

            // KARTU PENJELASAN
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                height: 300,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F8FF),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 5,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // GAMBAR MEMORY
                    Image.asset(
                      "assets/images/memory.png",
                      width: 100,
                      height: 100,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      "Ingat dan Peragakan",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF101B70),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      "Ingat gerakan isyarat untuk kata/kalimat berikut, "
                      "\nlalu peragakan dengan benar.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // AREA KAMERA
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 0),
                decoration: BoxDecoration(
                  color: Colors.black,
                  border: Border.all(
                    color: Colors.white,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // CAMERA PREVIEW
                    _buildCameraPreview(),

                    // ACCURACY
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        width: 85,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF292929)
                              .withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.only(left: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "ACCURACY",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  letterSpacing: 1,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                "2%",
                                style: TextStyle(
                                  color: Colors.cyanAccent,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // TRACKING
                    Positioned(
                      top: 70,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF292929)
                              .withOpacity(0.9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.center_focus_strong,
                              color: Colors.cyanAccent,
                              size: 14,
                            ),
                            SizedBox(width: 4),
                            Text(
                              "TRACKING",
                              style: TextStyle(
                                color: Colors.cyanAccent,
                                fontSize: 10,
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
          ],
        ),
      ),

      // TOMBOL BAWAH
      bottomNavigationBar: Container(
        color: const Color(0xFF102A43),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Row(
          children: [
            // ULANGI KATA
            Expanded(
              child: SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: _repeatWord,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF102A43),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    "Ulangi kata",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 10),

            // LANJUT
            Expanded(
              child: SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: _nextQuestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF087BCB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    "Lanjut",
                    style: TextStyle(
                      fontSize: 16,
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

  // CAMERA PREVIEW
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
        final previewSize =
            _cameraController!.value.previewSize!;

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
}
