
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class SpeachScreen extends StatefulWidget {
  const SpeachScreen({super.key});

  @override
  State<SpeachScreen> createState() => _SpeachScreenState();
}

class _SpeachScreenState extends State<SpeachScreen> {
  final TextEditingController _voiceTextController =
      TextEditingController();

  final FocusNode _textFocusNode = FocusNode();

  // VIDEO CONTROLLER
  late final VideoPlayerController _videoController;
  late final Future<void> _videoInitialization;

  String? _videoError;

  // STATUS ANIMASI
  bool _isLoadingAnimation = false;
  bool _showAnimation = false;

  // HASIL SUARA
  String _voiceResult = "Your voice:";

  @override
  void initState() {
    super.initState();

    // MEMUAT VIDEO MP4
    _videoController = VideoPlayerController.asset(
      'assets/images/speach.mp4',
    );

    _videoInitialization = _initializeVideo();
  }

  // INISIALISASI VIDEO
  Future<void> _initializeVideo() async {
    try {
      await _videoController.initialize();
      await _videoController.setLooping(true);
    } catch (e) {
      _videoError = e.toString();
    }
  }

  @override
  void dispose() {
    _voiceTextController.dispose();
    _textFocusNode.dispose();
    _videoController.dispose();
    super.dispose();
  }

  // MENJALANKAN ANIMASI MICROPHONE
  Future<void> _startAnimation() async {
    if (_isLoadingAnimation) return;

    setState(() {
      _isLoadingAnimation = true;
      _showAnimation = false;
      _voiceResult = "Your voice:";
    });

    // SIMULASI PROSES LOADING
    await Future.delayed(
      const Duration(milliseconds: 1500),
    );

    if (!mounted) return;

    // MENUNGGU VIDEO SIAP
    await _videoInitialization;

    if (!mounted) return;

    if (!_videoController.value.isInitialized) {
      setState(() {
        _isLoadingAnimation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Video gagal dimuat: ${_videoError ?? "Periksa file MP4"}',
          ),
        ),
      );

      return;
    }

    // MEMUTAR VIDEO DARI AWAL
    await _videoController.seekTo(Duration.zero);
    await _videoController.play();

    if (!mounted) return;

    setState(() {
      _isLoadingAnimation = false;
      _showAnimation = true;
      _voiceResult = 'Your voice: "How are you today?"';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF007EDA),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // =================================
            // HEADER
            // =================================
            Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                18,
                20,
                10,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 34,
                        ),
                      ),

                      const Spacer(),

                      const Text(
                        'Hearo Sign',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Spacer(),

                      const SizedBox(width: 34),
                    ],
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
                        children: [
                          Row(
                            children: [
                              _buildModeButton(
                                'Sign To Speech',
                                false,
                              ),

                              _buildModeButton(
                                'Speech To Sign',
                                true,
                              ),
                            ],
                          ),

                          // INNER SHADOW MODE
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 7,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.12),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // HIGHLIGHT MODE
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

            // =================================
            // PANEL PUTIH
            // =================================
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
                    final contentWidth =
                        (constraints.maxWidth - 44)
                            .clamp(0.0, 340.0)
                            .toDouble();

                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 15),

                          // =================================
                          // CARD ANIMASI / INSTRUKSI
                          // =================================
                          Container(
                            width: contentWidth,
                            height: contentWidth,
                            alignment: Alignment.center,

                            // PADDING HANYA UNTUK INSTRUKSI
                            padding: _showAnimation
                                ? EdgeInsets.zero
                                : const EdgeInsets.symmetric(
                                    horizontal: 15,
                                  ),

                            decoration: BoxDecoration(
                              color: const Color(0xFFD9D9D9),
                              borderRadius: BorderRadius.circular(8),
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

                            child: _isLoadingAnimation
                                ? _buildLoadingAnimation()
                                : _showAnimation
                                    ? _buildSpeechAnimation()
                                    : const Text(
                                        'Tap the microphone to use your voice,\n'
                                        'or type in the box to use text.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          height: 1.3,
                                        ),
                                      ),
                          ),

                          const SizedBox(height: 42),

                          // =================================
                          // YOUR VOICE
                          // =================================
                          Container(
                            width: 230,
                            height: 37,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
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
                            child: Text(
                              _voiceResult,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 25),

                          // =================================
                          // INPUT TEXT
                          // =================================
                          Container(
                            width: contentWidth,
                            height: 37,
                            padding: const EdgeInsets.only(
                              left: 12,
                              right: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD9D9D9),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.black54,
                                width: 0.7,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _voiceTextController,
                                    focusNode: _textFocusNode,
                                    keyboardType: TextInputType.text,
                                    textInputAction: TextInputAction.done,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black87,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: 'Typing here........',
                                      hintStyle: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black45,
                                      ),
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.only(
                                        bottom: 8,
                                      ),
                                    ),
                                  ),
                                ),

                                // TOMBOL KEYBOARD
                                GestureDetector(
                                  onTap: () {
                                    _textFocusNode.requestFocus();
                                  },
                                  child: Container(
                                    width: 42,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Icon(
                                      Icons.keyboard,
                                      color: Color(0xFFBDBDBD),
                                      size: 25,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 25),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),

            // =================================
            // FOOTER MICROPHONE - GLOSSY
            // =================================
            Container(
              width: double.infinity,
              color: const Color(0xFFF4F6FA),
              child: Container(
                height: 85,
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

                // EFEK GLASS
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(35),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // TOMBOL MICROPHONE
                      Center(
                        child: GestureDetector(
                          onTap: _startAnimation,
                          child: const Icon(
                            Icons.mic,
                            color: Colors.white,
                            size: 48,
                          ),
                        ),
                      ),

                      // INNER SHADOW BAGIAN ATAS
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

  // =================================
  // LOADING ANIMATION
  // =================================
  Widget _buildLoadingAnimation() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Loading animation...",
          style: TextStyle(
            color: Colors.black87,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 15),

        const SizedBox(
          width: 30,
          height: 30,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: Color(0xFF007EDA),
          ),
        ),
      ],
    );
  }

  // =================================
  // SPEECH MP4 ANIMATION
  // =================================
  Widget _buildSpeechAnimation() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: _videoController.value.size.width,
            height: _videoController.value.size.height,
            child: VideoPlayer(_videoController),
          ),
        ),
      ),
    );
  }

  // =================================
  // MODE BUTTON
  // =================================
  Widget _buildModeButton(String title, bool selected) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (!selected) {
            Navigator.pop(context);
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
                : null,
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
}
