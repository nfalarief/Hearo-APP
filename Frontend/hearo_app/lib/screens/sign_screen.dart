
import 'package:flutter/material.dart';
import 'speach_screen.dart';
import 'panduan_screen.dart';

class SignScreen extends StatefulWidget {
  const SignScreen({super.key});

  @override
  State<SignScreen> createState() => _SignScreenState();
}

class _SignScreenState extends State<SignScreen> {
  bool isSignToSpeech = true;
  bool showSignResult = false;

  static const String cameraImage =
      'assets/images/signtospeach.png';

  // SIMULASI PROSES TERJEMAHAN
  void _startTranslation() {
    setState(() {
      showSignResult = true;
    });
  }

  // FLIP CAMERA
  void _flipCamera() {
    // Fungsi pergantian kamera depan dan belakang
    // akan dihubungkan saat integrasi kamera perangkat.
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
                              _buildModeButton(
                                'Sign To Speech',
                                true,
                              ),
                              _buildModeButton(
                                'Speech To Sign',
                                false,
                              ),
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
                    final imageWidth =
                        (constraints.maxWidth - 44)
                            .clamp(0.0, 340.0)
                            .toDouble();

                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 22),

                          // PREVIEW KAMERA
                          Container(
                            width: imageWidth,
                            height: imageWidth,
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
                                Image.asset(
                                  cameraImage,
                                  fit: BoxFit.cover,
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
                            duration: const Duration(
                              milliseconds: 300,
                            ),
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
                        mainAxisAlignment:
                            MainAxisAlignment.spaceAround,
                        children: [
                          // FLIP CAMERA
                          _buildFooterButton(
                            icon: Icons.flip_camera_android,
                            backgroundColor:
                                const Color(0xFF064B93),
                            size: 42,
                            iconSize: 25,
                            onTap: _flipCamera,
                          ),

                          // TOMBOL REKAM
                          GestureDetector(
                            onTap: _startTranslation,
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
                            ),
                          ),

                          // SPEAKER
                          _buildFooterButton(
                            icon: Icons.volume_up,
                            backgroundColor: Colors.transparent,
                            size: 45,
                            iconSize: 36,
                            onTap: () {
                              // Fungsi speaker ditambahkan nanti.
                            },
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
      width: 230,
      height: 37,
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
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // TAMPILAN HASIL TERJEMAHAN
  Widget _buildTranslationResult() {
    return Column(
      key: const ValueKey('translation_result'),
      children: [
        const Text(
          'Translating into text...',
          style: TextStyle(
            color: Color(0xFF555555),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 8),

        Container(
          width: 260,
          constraints: const BoxConstraints(
            minHeight: 37,
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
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
            'Sign result: "How are you today?"',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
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
