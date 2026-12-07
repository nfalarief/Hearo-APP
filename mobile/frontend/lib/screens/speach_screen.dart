
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gif_view/gif_view.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:video_player/video_player.dart';

class _SignFrame {
  final String label;
  final String word;
  final String assetPath;

  const _SignFrame({
    required this.label,
    required this.word,
    required this.assetPath,
  });
}

enum _AnimationMode { none, video, gif, sequence }

class SpeachScreen extends StatefulWidget {
  const SpeachScreen({super.key});

  @override
  State<SpeachScreen> createState() => _SpeachScreenState();
}

class _SpeachScreenState extends State<SpeachScreen> {
  final TextEditingController _voiceTextController =
      TextEditingController();

  final FocusNode _textFocusNode = FocusNode();

  // SPEECH TO TEXT (VOICE NOTE)
  final SpeechToText _speechToText = SpeechToText();
  bool _speechInitialized = false;
  bool _isListening = false;
  String? _speechLocaleId;
  String _liveRecognizedWords = '';
  bool _hasConvertedCurrentUtterance = false;
  double _soundLevel = 0.0;

  // VIDEO CONTROLLER (FALLBACK FRASA KHUSUS)
  late final VideoPlayerController _videoController;
  late final Future<void> _videoInitialization;

  // STATE ANIMASI KATA -> ISYARAT
  _AnimationMode _animationMode = _AnimationMode.none;
  String? _activeGifAsset;
  String? _activeGifLabel;
  List<_SignFrame> _signFrames = [];
  int _currentFrameIndex = 0;
  bool _isPlayingSequence = false;
  Timer? _sequenceTimer;

  // HASIL SUARA / TEKS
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
      debugPrint('Video init error: $e');
    }
  }

  Future<bool> _ensureSpeechInitialized() async {
    if (_speechInitialized) return true;

    final available = await _speechToText.initialize(
      onStatus: (status) {
        if (!mounted) return;
        if (status == 'notListening' || status == 'done') {
          final pendingText = _liveRecognizedWords.trim();
          final shouldConvert =
              pendingText.isNotEmpty && !_hasConvertedCurrentUtterance;
          setState(() {
            _isListening = false;
            _soundLevel = 0.0;
          });
          if (shouldConvert) {
            _hasConvertedCurrentUtterance = true;
            _convertTextToSign(pendingText);
          }
        }
      },
      onError: (error) {
        if (!mounted) return;
        setState(() {
          _isListening = false;
          _soundLevel = 0.0;
        });

        String message = 'Gagal mengenali suara (${error.errorMsg}).';
        if (error.errorMsg == 'error_no_match' ||
            error.errorMsg == 'error_speech_timeout') {
          message = 'Suara tidak terdeteksi, coba bicara lebih dekat ke mikrofon.';
        } else if (error.errorMsg == 'error_permission') {
          message = 'Izin mikrofon ditolak. Aktifkan izin mikrofon di Pengaturan HP.';
        } else if (error.errorMsg == 'error_network' ||
            error.errorMsg == 'error_network_timeout') {
          message = 'Koneksi internet bermasalah untuk pengenalan suara.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      },
    );

    if (available) {
      _speechInitialized = true;
      try {
        final locales = await _speechToText.locales();
        for (final locale in locales) {
          final id = locale.localeId.toLowerCase();
          if (id == 'id_id' || id == 'id-id' || id.startsWith('id')) {
            _speechLocaleId = locale.localeId;
            break;
          }
        }
      } catch (_) {}
    }

    return available;
  }

  @override
  void dispose() {
    _sequenceTimer?.cancel();
    _speechToText.cancel();
    _voiceTextController.dispose();
    _textFocusNode.dispose();
    _videoController.dispose();
    super.dispose();
  }

  // VOICE NOTE: MULAI / HENTIKAN MENDENGARKAN
  Future<void> _toggleVoiceNote() async {
    if (_isListening) {
      await _speechToText.stop();
      if (!mounted) return;
      final pendingText = _liveRecognizedWords.trim();
      setState(() {
        _isListening = false;
        _soundLevel = 0.0;
      });
      if (pendingText.isNotEmpty && !_hasConvertedCurrentUtterance) {
        _hasConvertedCurrentUtterance = true;
        await _convertTextToSign(pendingText);
      }
      return;
    }

    FocusScope.of(context).unfocus();
    _stopCurrentAnimation();

    final available = await _ensureSpeechInitialized();
    if (!mounted) return;

    if (!available) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Layanan Speech Recognition tidak tersedia atau izin mikrofon belum diberikan.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isListening = true;
      _liveRecognizedWords = '';
      _hasConvertedCurrentUtterance = false;
      _soundLevel = 0.0;
      _voiceResult = 'Listening... Silakan bicara';
    });

    try {
      await _speechToText.listen(
        onResult: (result) {
          if (!mounted) return;
          final words = result.recognizedWords;
          _liveRecognizedWords = words;

          setState(() {
            if (words.isNotEmpty) {
              _voiceTextController.value = TextEditingValue(
                text: words,
                selection: TextSelection.collapsed(offset: words.length),
              );
              _voiceResult = 'Your voice: "$words"';
            }
          });

          if (result.finalResult &&
              words.trim().isNotEmpty &&
              !_hasConvertedCurrentUtterance) {
            _hasConvertedCurrentUtterance = true;
            setState(() {
              _isListening = false;
              _soundLevel = 0.0;
            });
            _convertTextToSign(words);
          }
        },
        onSoundLevelChange: (level) {
          if (!mounted || !_isListening) return;
          setState(() {
            _soundLevel = level;
          });
        },
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          partialResults: true,
          cancelOnError: true,
          localeId: _speechLocaleId,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isListening = false;
        _soundLevel = 0.0;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak dapat memulai mikrofon: $e')),
      );
    }
  }

  void _stopCurrentAnimation() {
    _sequenceTimer?.cancel();
    _sequenceTimer = null;
    if (_videoController.value.isInitialized &&
        _videoController.value.isPlaying) {
      _videoController.pause();
    }
    _isPlayingSequence = false;
  }

  // MENGUBAH KATA / SUARA MENJADI ANIMASI BAHASA ISYARAT
  Future<void> _convertTextToSign(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ketik kata atau rekam suara terlebih dahulu.'),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    _stopCurrentAnimation();

    final normalized = text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Frasa dengan aset GIF/Video khusus
    if (normalized == 'selamat siang') {
      setState(() {
        _voiceResult = 'Your voice: "$text"';
        _animationMode = _AnimationMode.gif;
        _activeGifAsset = 'assets/images/intermediate1.gif';
        _activeGifLabel = 'Selamat Siang';
        _signFrames = [];
      });
      return;
    }

    if (normalized == 'siapa namamu' || normalized == 'siapa nama kamu') {
      setState(() {
        _voiceResult = 'Your voice: "$text"';
        _animationMode = _AnimationMode.gif;
        _activeGifAsset = 'assets/images/intermediate2.gif';
        _activeGifLabel = 'Siapa Namamu?';
        _signFrames = [];
      });
      return;
    }

    if (normalized == 'how are you' || normalized == 'how are you today') {
      await _videoInitialization;
      if (!mounted) return;

      if (_videoController.value.isInitialized) {
        await _videoController.seekTo(Duration.zero);
        await _videoController.play();
        if (!mounted) return;
        setState(() {
          _voiceResult = 'Your voice: "$text"';
          _animationMode = _AnimationMode.video;
          _activeGifAsset = null;
          _signFrames = [];
        });
        return;
      }
    }

    // Konversi kata menjadi urutan animasi isyarat huruf & angka BISINDO
    final frames = _buildSignFrames(normalized);
    if (frames.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan huruf (A-Z) atau angka (1-10) untuk dianimasikan.'),
        ),
      );
      return;
    }

    setState(() {
      _voiceResult = 'Your voice: "$text"';
      _animationMode = _AnimationMode.sequence;
      _activeGifAsset = null;
      _signFrames = frames;
      _currentFrameIndex = 0;
      _isPlayingSequence = true;
    });

    _startSequencePlayback();
  }

  List<_SignFrame> _buildSignFrames(String normalizedText) {
    final frames = <_SignFrame>[];
    final words = normalizedText.split(' ').where((w) => w.isNotEmpty);

    for (final word in words) {
      int i = 0;
      while (i < word.length) {
        if (i + 1 < word.length && word.substring(i, i + 2) == '10') {
          frames.add(
            _SignFrame(
              label: '10',
              word: word.toUpperCase(),
              assetPath: 'assets/images/10.png',
            ),
          );
          i += 2;
          continue;
        }

        final ch = word[i];
        if (RegExp(r'[a-z]').hasMatch(ch) || RegExp(r'[1-9]').hasMatch(ch)) {
          frames.add(
            _SignFrame(
              label: ch.toUpperCase(),
              word: word.toUpperCase(),
              assetPath: 'assets/images/$ch.png',
            ),
          );
        }
        i++;
      }
    }

    return frames;
  }

  void _startSequencePlayback() {
    _sequenceTimer?.cancel();
    if (_signFrames.isEmpty) return;

    _sequenceTimer = Timer.periodic(
      const Duration(milliseconds: 800),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_currentFrameIndex < _signFrames.length - 1) {
          setState(() {
            _currentFrameIndex++;
          });
        } else {
          timer.cancel();
          setState(() {
            _isPlayingSequence = false;
          });
        }
      },
    );
  }

  void _toggleSequencePlayPause() {
    if (_signFrames.isEmpty) return;
    if (_isPlayingSequence) {
      _sequenceTimer?.cancel();
      setState(() {
        _isPlayingSequence = false;
      });
    } else {
      if (_currentFrameIndex >= _signFrames.length - 1) {
        _currentFrameIndex = 0;
      }
      setState(() {
        _isPlayingSequence = true;
      });
      _startSequencePlayback();
    }
  }

  void _replaySequence() {
    if (_signFrames.isEmpty) return;
    _sequenceTimer?.cancel();
    setState(() {
      _currentFrameIndex = 0;
      _isPlayingSequence = true;
    });
    _startSequencePlayback();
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
                            padding: _animationMode == _AnimationMode.video ||
                                    _animationMode == _AnimationMode.gif
                                ? EdgeInsets.zero
                                : const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 12,
                                  ),

                            decoration: BoxDecoration(
                              color: _animationMode == _AnimationMode.sequence
                                  ? const Color(0xFFF2F8FD)
                                  : const Color(0xFFD9D9D9),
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

                            child: _isListening
                                ? _buildListeningAnimation()
                                : _buildAnimationContent(),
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
                                    textInputAction: TextInputAction.send,
                                    onSubmitted: (value) {
                                      _convertTextToSign(value);
                                    },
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
                                    width: 36,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Icon(
                                      Icons.keyboard,
                                      color: Color(0xFFBDBDBD),
                                      size: 22,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 4),

                                // TOMBOL KONVERSI TEKS KE ANIMASI
                                GestureDetector(
                                  onTap: () {
                                    _convertTextToSign(
                                      _voiceTextController.text,
                                    );
                                  },
                                  child: Container(
                                    width: 34,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0067B8),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 22,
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
                      // TOMBOL MICROPHONE (VOICE NOTE)
                      Center(
                        child: GestureDetector(
                          onTap: _toggleVoiceNote,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: _isListening ? 66 : 58,
                            height: _isListening ? 66 : 58,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _isListening
                                  ? const Color(0xFFD9534F)
                                  : Colors.white.withValues(alpha: 0.16),
                              border: _isListening
                                  ? Border.all(color: Colors.white, width: 2)
                                  : null,
                            ),
                            child: Icon(
                              _isListening ? Icons.stop_rounded : Icons.mic,
                              color: Colors.white,
                              size: _isListening ? 38 : 42,
                            ),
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
  // LISTENING ANIMATION (VOICE NOTE)
  // =================================
  Widget _buildListeningAnimation() {
    final normalizedLevel = (_soundLevel.clamp(0.0, 10.0)) / 10.0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 78 + (normalizedLevel * 22),
          height: 78 + (normalizedLevel * 22),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF007EDA).withValues(alpha: 0.18),
          ),
          child: Center(
            child: Container(
              width: 62,
              height: 62,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF007EDA),
              ),
              child: const Icon(
                Icons.mic,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Sedang mendengarkan suara...',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _liveRecognizedWords.isEmpty
              ? 'Ucapkan kata atau kalimat sekarang'
              : '"$_liveRecognizedWords"',
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF0067B8),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Ketuk tombol merah di bawah untuk berhenti',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // =================================
  // KONTEN ANIMASI ISYARAT
  // =================================
  Widget _buildAnimationContent() {
    switch (_animationMode) {
      case _AnimationMode.video:
        return _buildSpeechAnimation();
      case _AnimationMode.gif:
        return _buildGifAnimation();
      case _AnimationMode.sequence:
        return _buildSequenceAnimation();
      case _AnimationMode.none:
        return const Text(
          'Tap the microphone to use your voice,\n'
          'or type in the box to use text.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.black,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
        );
    }
  }

  Widget _buildGifAnimation() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: const Color(0xFFF2F8FD),
            child: GifView.asset(
              _activeGifAsset ?? 'assets/images/intermediate1.gif',
              fit: BoxFit.contain,
              frameRate: 24,
              filterQuality: FilterQuality.low,
            ),
          ),
          if (_activeGifLabel != null)
            Positioned(
              left: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0067B8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _activeGifLabel!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSequenceAnimation() {
    if (_signFrames.isEmpty) {
      return const SizedBox.shrink();
    }
    final frame = _signFrames[_currentFrameIndex];

    return Column(
      children: [
        // INFO KATA & HURUF AKTIF
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF0067B8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Kata: ${frame.word}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              '${_currentFrameIndex + 1} / ${_signFrames.length}',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        const SizedBox(height: 6),

        // GAMBAR ANIMASI ISYARAT PER HURUF/ANGKA
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, anim) =>
                FadeTransition(opacity: anim, child: child),
            child: Column(
              key: ValueKey('${frame.word}-${frame.label}-$_currentFrameIndex'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Image.asset(
                    frame.assetPath,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.sign_language,
                      size: 80,
                      color: Color(0xFF0067B8),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF007EDA),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    frame.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 6),

        // PROGRESS CHIP & KONTROL PLAY/REPLAY
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(_signFrames.length, (idx) {
                    final active = idx == _currentFrameIndex;
                    return GestureDetector(
                      onTap: () {
                        _sequenceTimer?.cancel();
                        setState(() {
                          _currentFrameIndex = idx;
                          _isPlayingSequence = false;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF0067B8)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(0xFF0067B8).withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          _signFrames[idx].label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: active
                                ? Colors.white
                                : const Color(0xFF0067B8),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(width: 6),
            InkWell(
              onTap: _toggleSequencePlayPause,
              child: Icon(
                _isPlayingSequence
                    ? Icons.pause_circle_filled
                    : Icons.play_circle_filled,
                color: const Color(0xFF0067B8),
                size: 26,
              ),
            ),
            const SizedBox(width: 4),
            InkWell(
              onTap: _replaySequence,
              child: const Icon(
                Icons.replay_circle_filled,
                color: Color(0xFF007EDA),
                size: 26,
              ),
            ),
          ],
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
