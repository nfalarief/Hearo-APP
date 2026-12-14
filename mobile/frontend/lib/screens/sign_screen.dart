import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../services/api_service.dart';
import '../services/voice_settings_service.dart';
import 'speach_screen.dart';
import 'panduan_screen.dart';

class SignScreen extends StatefulWidget {
  const SignScreen({super.key});

  @override
  State<SignScreen> createState() => _SignScreenState();
}

class _SignScreenState extends State<SignScreen>
    with WidgetsBindingObserver {
  bool isSignToSpeech = true;
  bool showSignResult = false;
  bool isDetecting = false;
  bool isRecording = false;
  String _lastDetectedLetters = '';
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;
  bool _ttsInitialized = false;

  String? detectedText;
  String? errorMessage;

  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;
  CameraController? _cameraController;
  bool _isCameraReady = false;
  String? _cameraError;

  static const String cameraImage = 'assets/images/signtospeach.png';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _cameraController;

    if (controller == null || !controller.value.isInitialized) {
      if (state == AppLifecycleState.resumed) {
        _initCamera();
      }
      return;
    }

    if (state == AppLifecycleState.inactive) {
      _isCameraReady = false;
      isRecording = false;
      controller.dispose();
      _cameraController = null;
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();

      if (_cameras.isEmpty) {
        if (!mounted) return;

        setState(() {
          _cameraError = 'Kamera tidak ditemukan di perangkat.';
        });
        return;
      }

      if (_selectedCameraIndex >= _cameras.length) {
        _selectedCameraIndex = 0;
      }

      await _startCamera(_cameras[_selectedCameraIndex]);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cameraError =
            'Izin kamera ditolak atau kamera sedang dipakai.';
      });
    }
  }

  Future<void> _startCamera(CameraDescription camera) async {
    final previous = _cameraController;
    _cameraController = null;

    if (previous != null) {
      await previous.dispose();
    }

    final controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    _cameraController = controller;

    try {
      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _isCameraReady = true;
        _cameraError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isCameraReady = false;
        _cameraError = 'Tidak dapat membuka kamera: $e';
      });
    }
  }

  Future<void> _speakDetectedText() async {
    if (_isSpeaking) {
      await _flutterTts.stop();
      if (mounted) {
        setState(() {
          _isSpeaking = false;
        });
      }
      return;
    }

    final text = detectedText?.trim() ?? '';
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada hasil scan untuk disuarakan.'),
        ),
      );
      return;
    }

    try {
      if (!_ttsInitialized) {
        await _flutterTts.awaitSpeakCompletion(true);
        _flutterTts.setCompletionHandler(() {
          if (mounted) {
            setState(() {
              _isSpeaking = false;
            });
          }
        });
        _flutterTts.setCancelHandler(() {
          if (mounted) {
            setState(() {
              _isSpeaking = false;
            });
          }
        });
        _ttsInitialized = true;
      }

      final settings = await VoiceSettingsService.applyToTts(_flutterTts);
      if (!mounted) return;

      if (!settings.listenMode) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Listen Mode nonaktif. Aktifkan di menu Account untuk memutar suara.',
            ),
          ),
        );
        return;
      }

      setState(() {
        _isSpeaking = true;
      });

      final result = await _flutterTts.speak(text);
      if (!mounted) return;

      setState(() {
        _isSpeaking = false;
      });

      if (result != 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memutar suara pada perangkat ini.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSpeaking = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyuarakan hasil scan: $e')),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  // MULAI / HENTIKAN DETEKSI BERKELANJUTAN
  Future<void> _toggleRecording() async {
    if (isRecording) {
      setState(() {
        isRecording = false;
        isDetecting = false;
      });
      return;
    }

    final controller = _cameraController;

    if (controller == null || !controller.value.isInitialized) {
      setState(() {
        showSignResult = true;
        errorMessage = 'Kamera belum siap.';
      });
      return;
    }

    setState(() {
      isRecording = true;
      isDetecting = false;
      showSignResult = true;
      detectedText = '';
      errorMessage = null;
      _lastDetectedLetters = '';
    });

    while (mounted && isRecording) {
      final activeController = _cameraController;

      if (activeController == null ||
          !activeController.value.isInitialized) {
        if (mounted) {
          setState(() {
            isRecording = false;
            isDetecting = false;
            errorMessage = 'Kamera terputus. Coba mulai rekam lagi.';
          });
        }
        break;
      }

      try {
        setState(() {
          isDetecting = true;
        });

        final file = await activeController.takePicture();
        final bytes = await file.readAsBytes();
        final result = await ApiService.detectSign(bytes);

        if (!mounted || !isRecording) break;

        if (result.success) {
          final detections = (result.data['detections'] as List?) ?? [];

          final chosen = detections
              .where((d) => d['kind'] == 'bisindo')
              .toList();

          final newLetters = chosen
              .map(
                (d) => d['label']?.toString().trim().toUpperCase() ?? '',
              )
              .where((label) => label.isNotEmpty)
              .toSet()
              .join();

          setState(() {
            if (newLetters.isEmpty) {
              // Tangan yang dilepas memberi kesempatan merekam huruf yang sama lagi.
              _lastDetectedLetters = '';
            } else if (newLetters != _lastDetectedLetters) {
              detectedText = '${detectedText ?? ''}$newLetters';
              _lastDetectedLetters = newLetters;
            }

            isDetecting = false;
            errorMessage = null;
          });
        } else {
          setState(() {
            errorMessage =
                result.errorMessage ?? 'Gagal mendeteksi isyarat.';
            isRecording = false;
            isDetecting = false;
          });
          break;
        }
      } catch (e) {
        if (!mounted) return;

        setState(() {
          errorMessage = 'Gagal mengambil atau mengirim gambar kamera.';
          isRecording = false;
          isDetecting = false;
        });
        break;
      }

      // Jeda agar kamera dan server tidak menerima permintaan terlalu rapat.
      await Future.delayed(const Duration(milliseconds: 700));
    }

    if (mounted) {
      setState(() {
        isDetecting = false;
      });
    }
  }

  // HAPUS HASIL DAN SIAPKAN REKAMAN BARU
  void _resetTranslation() {
    setState(() {
      isRecording = false;
      isDetecting = false;
      showSignResult = true;
      detectedText = '';
      errorMessage = null;
      _lastDetectedLetters = '';
    });
  }

  // FLIP CAMERA
  Future<void> _flipCamera() async {
    if (_cameras.length < 2) return;

    _selectedCameraIndex =
        (_selectedCameraIndex + 1) % _cameras.length;

    setState(() {
      _isCameraReady = false;
    });

    await _startCamera(_cameras[_selectedCameraIndex]);
  }

  // BUKA PANDUAN
  void _openPanduan() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const PanduanScreen(),
    );
  }

  // MEMBUKA HALAMAN SPEECH TO SIGN
  void _openSpeachScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SpeachScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF007EDA),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Column(
                children: [
                  SizedBox(
                    height: 34,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // TOMBOL KEMBALI
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 34,
                            ),
                          ),
                        ),

                        // JUDUL
                        const Center(
                          child: Text(
                            'Hearo Sign',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        // TOMBOL PANDUAN
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: _openPanduan,
                            child: Container(
                              width: 48,
                              height: 27,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.8),
                                  width: 1,
                                ),
                              ),
                              child: const Text(
                                'Panduan',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // PILIHAN MODE
                  Container(
                    width: 265,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: const Color(0xFF005B9E),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.20),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Row(
                            children: [
                              _buildModeButton('Sign To Speech', true),
                              _buildModeButton('Speech To Sign', false),
                            ],
                          ),

                          // INNER SHADOW ATAS
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 8,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.15),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // HIGHLIGHT KACA BAWAH
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            height: 5,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Colors.white.withOpacity(0.22),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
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

            // PANEL UTAMA
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF4F6FA),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final imageWidth = constraints.maxWidth - 44;
                    final imageHeight = constraints.maxHeight * 0.62;
                      

                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 22),

                          // PREVIEW KAMERA
                          Container(                          
                            width: imageWidth,
                            height: imageHeight,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: Colors.black12,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.20),
                                  blurRadius: 5,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (_isCameraReady &&
                                    _cameraController != null &&
                                    _cameraController!.value.isInitialized)
                                  ClipRect(
                                    child: FittedBox(
                                      fit: BoxFit.cover,
                                      child: SizedBox(
                                        width: _cameraController!
                                                .value.previewSize?.height ??
                                            imageWidth,
                                        height: _cameraController!
                                                .value.previewSize?.width ??
                                            imageWidth,
                                        child: CameraPreview(
                                          _cameraController!,
                                        ),
                                      ),
                                    ),
                                  )
                                else if (_cameraError != null)
                                  Container(
                                    color: Colors.black87,
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.videocam_off,
                                          color: Colors.white70,
                                          size: 40,
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          _cameraError!,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        ElevatedButton(
                                          onPressed: _initCamera,
                                          child: const Text('Coba Lagi'),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(
                                        cameraImage,
                                        fit: BoxFit.cover,
                                      ),
                                      const Center(
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),

                                // FRAME FOKUS KUNING
                                CustomPaint(
                                  painter: _CameraFramePainter(),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // AREA HASIL TERJEMAHAN
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: showSignResult
                                ? _buildTranslationResult()
                                : _buildEmptyResult(),
                          ),

                          const SizedBox(height: 30),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),

            // FOOTER SIGN TO SPEECH
            Container(
              width: double.infinity,
              color: const Color(0xFFF4F6FA),
              child: Container(
                height: 95,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(35),
                  ),

                  // GRADASI GLOSSY
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF0785D8),
                      Color(0xFF007EDA),
                      Color(0xFF0075C9),
                    ],
                    stops: [0.0, 0.3, 1.0],
                  ),

                  // BORDER ATAS
                  border: const Border(
                    top: BorderSide(
                      color: Color(0xFF005B9E),
                      width: 1.2,
                    ),
                  ),

                  // BAYANGAN LUAR
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.28),
                      blurRadius: 12,
                      spreadRadius: 1,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),

                // EFEK GLASS FOOTER
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(35),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          // FLIP CAMERA
                          _buildFooterButton(
                            icon: Icons.flip_camera_android,
                            backgroundColor: const Color(0xFF064B93),
                            size: 42,
                            iconSize: 25,
                            onTap: _flipCamera,
                          ),

                          // TOMBOL REKAM
                          GestureDetector(
                            onTap: _toggleRecording,
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFF83758),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.18),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Icon(
                                  isRecording
                                      ? Icons.stop
                                      : Icons.fiber_manual_record,
                                  color: Colors.white,
                                  size: isRecording ? 34 : 38,
                                ),
                              ),
                            ),
                          ),

                          // SPEAKER
                          _buildFooterButton(
                            icon: _isSpeaking
                                ? Icons.volume_off
                                : Icons.volume_up,
                            backgroundColor: Colors.transparent,
                            size: 45,
                            iconSize: 36,
                            onTap: _speakDetectedText,
                          ),
                        ],
                      ),

                      // INNER SHADOW ATAS
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 12,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withOpacity(0.20),
                                  Colors.black.withOpacity(0.06),
                                  Colors.transparent,
                                ],
                                stops: [0.0, 0.4, 1.0],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // HIGHLIGHT KACA
                      Positioned(
                        top: 1,
                        left: 25,
                        right: 25,
                        height: 2,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.20),
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TAMPILAN AWAL SIGN RESULT
  Widget _buildEmptyResult() {
    return Container(
      key: const ValueKey('empty_result'),
      width: 200,
      height: 50,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF0067B8),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.20),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Text(
        'Sign result:',
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // TAMPILAN HASIL TERJEMAHAN
  Widget _buildTranslationResult() {
    final statusLabel = isRecording
        ? (isDetecting
            ? 'Mendeteksi gerakan isyarat...'
            : 'Rekaman aktif')
        : (errorMessage != null
            ? 'Terjadi kendala'
            : 'Hasil deteksi AI:');

    final resultText = errorMessage ??
        ((detectedText == null || detectedText!.isEmpty)
            ? (isRecording ? 'Arahkan tangan ke kamera' : 'Belum ada hasil')
            : detectedText!);

    return Column(
      key: const ValueKey('translation_result'),
      children: [
        Text(
          statusLabel,
          style: const TextStyle(
            color: Color(0xFF555555),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 230,
          constraints: const BoxConstraints(minHeight: 60),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: errorMessage != null
                ? const Color(0xFFC62828)
                : const Color(0xFF0067B8),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.20),
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            resultText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _resetTranslation,
          icon: const Icon(Icons.refresh, size: 20),
          label: const Text('Ulangi'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF0067B8),
            side: const BorderSide(color: Color(0xFF0067B8)),
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 9,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ),
      ],
    );
  }

  // MODE SELECTION
  Widget _buildModeButton(String title, bool isFirst) {
    final selected = isFirst == isSignToSpeech;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (isFirst) {
            setState(() {
              isSignToSpeech = true;
            });
          } else {
            _openSpeachScreen();
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF087EDA),
                      Color(0xFF0067B8),
                    ],
                  )
                : null,
            color: selected ? null : Colors.white,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                    BoxShadow(
                      color: Colors.white.withOpacity(0.25),
                      blurRadius: 2,
                      offset: const Offset(0, -1),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.10),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : const Color(0xFF0067B8),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // FOOTER BUTTON
  Widget _buildFooterButton({
    required IconData icon,
    required Color backgroundColor,
    required double size,
    required double iconSize,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: iconSize,
        ),
      ),
    );
  }
}

// CAMERA FRAME PAINTER
class _CameraFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFC107)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const double length = 50;
    const double inset = 10;

    final path = Path();

    // KIRI ATAS
    path.moveTo(inset, inset + length);
    path.lineTo(inset, inset);
    path.lineTo(inset + length, inset);

    // KANAN ATAS
    path.moveTo(size.width - inset - length, inset);
    path.lineTo(size.width - inset, inset);
    path.lineTo(size.width - inset, inset + length);

    // KIRI BAWAH
    path.moveTo(inset, size.height - inset - length);
    path.lineTo(inset, size.height - inset);
    path.lineTo(inset + length, size.height - inset);

    // KANAN BAWAH
    path.moveTo(
      size.width - inset - length,
      size.height - inset,
    );
    path.lineTo(
      size.width - inset,
      size.height - inset,
    );
    path.lineTo(
      size.width - inset,
      size.height - inset - length,
    );

    // TENGAH ATAS
    path.moveTo(size.width * 0.40, inset);
    path.lineTo(size.width * 0.60, inset);

    // TENGAH BAWAH
    path.moveTo(
      size.width * 0.40,
      size.height - inset,
    );
    path.lineTo(
      size.width * 0.60,
      size.height - inset,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}