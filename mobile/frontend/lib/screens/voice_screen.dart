
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'voice_panduan_screen.dart';
import '../services/api_service.dart';
import '../services/voice_settings_service.dart';

class _QuickPhraseItem {
  final String id;
  final String text;
  final bool isCustom;

  const _QuickPhraseItem({
    required this.id,
    required this.text,
    required this.isCustom,
  });
}

class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  final TextEditingController _replyController =
      TextEditingController();

  // TEXT TO SPEECH
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;
  bool _ttsInitialized = false;
  VoiceSettings _voiceSettings = const VoiceSettings();

  // SPEECH TO TEXT (REKAM SUARA -> KATA)
  final SpeechToText _speechToText = SpeechToText();
  bool _speechInitialized = false;
  bool _isListening = false;
  String? _speechLocaleId;
  String _recognizedSpeech = '';
  String _statusText = "Ketuk mikrofon untuk merekam suara";

  // QUICK PHRASES dari API
  static const List<_QuickPhraseItem> _defaultQuickPhrases = [
    _QuickPhraseItem(id: '', text: 'Terimakasih', isCustom: false),
    _QuickPhraseItem(id: '', text: 'Sama-sama', isCustom: false),
    _QuickPhraseItem(id: '', text: 'Ok', isCustom: false),
    _QuickPhraseItem(id: '', text: 'Sampai nanti', isCustom: false),
    _QuickPhraseItem(id: '', text: 'Saya', isCustom: false),
    _QuickPhraseItem(id: '', text: 'Kamu', isCustom: false),
  ];

  List<_QuickPhraseItem> _quickPhrases = [];
  bool _loadingPhrases = false;
  bool _deletingPhrase = false;

  @override
  void initState() {
    super.initState();
    VoiceSettingsService.notifier.addListener(_onVoiceSettingsChanged);
    _initTts();
    _loadQuickPhrases();
  }

  void _onVoiceSettingsChanged() {
    if (!mounted) return;
    final updated = VoiceSettingsService.notifier.value;
    setState(() {
      _voiceSettings = updated;
    });
    if (!updated.listenMode && _isSpeaking) {
      _flutterTts.stop();
    }
  }

  Future<void> _initTts() async {
    try {
      await _flutterTts.awaitSpeakCompletion(true);
      final settings = await VoiceSettingsService.applyToTts(_flutterTts);
      if (mounted) {
        setState(() {
          _voiceSettings = settings;
        });
      }

      _flutterTts.setStartHandler(() {
        if (!mounted) return;
        setState(() {
          _isSpeaking = true;
        });
      });

      _flutterTts.setCompletionHandler(() {
        if (!mounted) return;
        setState(() {
          _isSpeaking = false;
          _statusText = _isListening
              ? "Sedang mendengarkan....."
              : "Selesai disuarakan";
        });
      });

      _flutterTts.setCancelHandler(() {
        if (!mounted) return;
        setState(() {
          _isSpeaking = false;
          _statusText = _isListening
              ? "Sedang mendengarkan....."
              : "Pemutaran dihentikan";
        });
      });

      _flutterTts.setErrorHandler((msg) {
        if (!mounted) return;
        setState(() {
          _isSpeaking = false;
          _statusText = "Gagal menyuarakan teks: $msg";
        });
      });

      _ttsInitialized = true;
    } catch (e) {
      debugPrint('TTS init error: $e');
    }
  }

  // LOAD QUICK PHRASES DARI BACKEND
  Future<void> _loadQuickPhrases() async {
    setState(() => _loadingPhrases = true);
    final result = await ApiService.getQuickPhrases();
    if (mounted) {
      setState(() {
        _loadingPhrases = false;
        if (result.success && result.data != null) {
          final list = result.data as List<dynamic>;
          _quickPhrases = list
              .map((e) {
                final text = (e['phraseText'] ?? e['phrase'] ?? '').toString();
                final id = (e['id'] ?? '').toString();
                final isCustom = e['userId'] != null && id.isNotEmpty;
                return _QuickPhraseItem(id: id, text: text, isCustom: isCustom);
              })
              .where((item) => item.text.isNotEmpty)
              .toList();
          if (_quickPhrases.isEmpty) {
            _quickPhrases = List<_QuickPhraseItem>.from(_defaultQuickPhrases);
          }
        } else {
          // Fallback ke data statis jika API gagal
          _quickPhrases = List<_QuickPhraseItem>.from(_defaultQuickPhrases);
        }
      });
    }
  }

  void _openPanduan() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const VoicePanduanScreen(),
    );
  }

  Future<bool> _ensureSpeechInitialized() async {
    if (_speechInitialized) return true;

    final available = await _speechToText.initialize(
      onStatus: (status) {
        if (!mounted) return;
        if (status == 'notListening' || status == 'done') {
          setState(() {
            _isListening = false;
            if (!_isSpeaking) {
              _statusText = _recognizedSpeech.isNotEmpty
                  ? "Selesai merekam suara"
                  : "Ketuk mikrofon untuk merekam suara";
            }
          });
        }
      },
      onError: (error) {
        if (!mounted) return;
        String message = 'Gagal mengenali suara (${error.errorMsg})';
        if (error.errorMsg == 'error_no_match' ||
            error.errorMsg == 'error_speech_timeout') {
          message = 'Suara tidak terdengar jelas, coba lagi.';
        } else if (error.errorMsg == 'error_permission') {
          message = 'Izin mikrofon ditolak. Aktifkan di Pengaturan HP.';
        } else if (error.errorMsg == 'error_network' ||
            error.errorMsg == 'error_network_timeout') {
          message = 'Koneksi internet bermasalah untuk pengenalan suara.';
        }

        setState(() {
          _isListening = false;
          _statusText = message;
        });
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

  // REKAM SUARA MENJADI KATA-KATA (STT)
  Future<void> _toggleMicrophone() async {
    if (_isListening) {
      await _speechToText.stop();
      if (!mounted) return;
      setState(() {
        _isListening = false;
        _statusText = _recognizedSpeech.isNotEmpty
            ? "Selesai merekam suara"
            : "Mikrofon dijeda";
      });
      return;
    }

    if (_isSpeaking) {
      await _flutterTts.stop();
    }

    final available = await _ensureSpeechInitialized();
    if (!mounted) return;

    if (!available) {
      setState(() {
        _statusText = "Izin mikrofon atau layanan suara tidak tersedia";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Layanan pengenalan suara tidak tersedia atau izin mikrofon ditolak.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isListening = true;
      _statusText = "Sedang mendengarkan.....";
    });

    try {
      await _speechToText.listen(
        onResult: (result) {
          if (!mounted) return;
          setState(() {
            if (result.recognizedWords.isNotEmpty) {
              _recognizedSpeech = result.recognizedWords;
            }
            if (result.finalResult) {
              _isListening = false;
              _statusText = _recognizedSpeech.isNotEmpty
                  ? "Selesai merekam suara"
                  : "Suara tidak terdeteksi";
            }
          });
        },
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          partialResults: true,
          cancelOnError: true,
          localeId: _speechLocaleId,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isListening = false;
        _statusText = "Gagal memulai mikrofon: $e";
      });
    }
  }

  // SUARAKAN TEKS MENJADI AUDIO (TTS)
  Future<void> _speakReply() async {
    if (_isSpeaking) {
      await _flutterTts.stop();
      if (!mounted) return;
      setState(() {
        _isSpeaking = false;
        _statusText = _isListening
            ? "Sedang mendengarkan....."
            : "Pemutaran dihentikan";
      });
      return;
    }

    final text = _replyController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _statusText = "Masukkan kata atau pilih frasa terlebih dahulu";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ketik atau pilih kata dulu sebelum menekan SUARAKAN.'),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    if (!_ttsInitialized) {
      await _initTts();
    }

    final settings = await VoiceSettingsService.applyToTts(_flutterTts);
    if (!mounted) return;

    setState(() {
      _voiceSettings = settings;
    });

    if (!settings.listenMode) {
      setState(() {
        _isSpeaking = false;
        _statusText = "Listen Mode nonaktif (tidak ada suara)";
      });
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Listen Mode sedang nonaktif sehingga tidak ada suara. Aktifkan di menu Account.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isSpeaking = true;
      _statusText =
          'Menyuarakan (${settings.selectedVoice.label}): "$text"';
    });

    try {
      final result = await _flutterTts.speak(text);
      if (!mounted) return;

      if (result != 1) {
        setState(() {
          _isSpeaking = false;
          _statusText = "Gagal memutar suara pada perangkat ini";
        });
      } else {
        setState(() {
          _isSpeaking = false;
          _statusText = 'Selesai disuarakan: "$text"';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSpeaking = false;
        _statusText = "Terjadi kesalahan audio: $e";
      });
    }
  }

  // MEMASUKKAN FRASE CEPAT KE KOLOM BALASAN
  void _selectPhrase(String phrase) {
    _replyController.value = TextEditingValue(
      text: phrase,
      selection: TextSelection.collapsed(
        offset: phrase.length,
      ),
    );
  }

  @override
  void dispose() {
    VoiceSettingsService.notifier.removeListener(_onVoiceSettingsChanged);
    _speechToText.cancel();
    _flutterTts.stop();
    _replyController.dispose();
    super.dispose();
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
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 20,
              ),
              child: SizedBox(
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // TOMBOL KEMBALI
                    Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 34,
                        ),
                      ),
                    ),

                    // JUDUL DAN SUBTITLE
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 58,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Hearo Voice",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Suara jadi teks, Teks jadi suara",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // TOMBOL PANDUAN
                    // TOMBOL PANDUAN
Align(
  alignment: Alignment.centerRight,
  child: Transform.translate(
    offset: const Offset(0, -11),
    child: GestureDetector(
      onTap: _openPanduan,
      child: Container(
        width: 65,
        height: 35,
        alignment: Alignment.center,
        decoration: BoxDecoration(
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
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ),
  ),
),
                  ],
                ),
              ),
            ),

            // BODY
            Expanded(
              child: Stack(
                children: [
                  // BACKGROUND BIRU TUA
                  Positioned(
                    top: 95,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF102A43),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(40),
                        ),
                      ),
                    ),
                  ),

                  SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 20),

                        // CARD 1
                        Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 22,
                          ),
                          width: double.infinity,
                          padding: const EdgeInsets.all(25),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(.15),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                _recognizedSpeech.isNotEmpty
                                    ? _recognizedSpeech
                                    : (_isListening
                                        ? "Silakan bicara sekarang..."
                                        : "Ketuk mikrofon untuk\nmengubah suara jadi teks"),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: _recognizedSpeech.isNotEmpty ? 24 : 20,
                                  fontWeight: FontWeight.bold,
                                  color: _recognizedSpeech.isNotEmpty
                                      ? Colors.black87
                                      : Colors.black54,
                                ),
                              ),

                              if (_recognizedSpeech.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                TextButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _recognizedSpeech = '';
                                      _statusText = _isListening
                                          ? "Sedang mendengarkan....."
                                          : "Ketuk mikrofon untuk merekam suara";
                                    });
                                  },
                                  icon: const Icon(Icons.refresh, size: 18),
                                  label: const Text("Hapus teks"),
                                ),
                              ],

                              const SizedBox(height: 25),

                              // TOMBOL MICROPHONE
                              GestureDetector(
                                onTap: _toggleMicrophone,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    color: _isListening
                                        ? const Color(0xFFD9534F)
                                        : const Color(0xFF0067B8),
                                    borderRadius: BorderRadius.circular(35),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: .2),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    _isListening ? Icons.stop_rounded : Icons.mic,
                                    color: Colors.white,
                                    size: 50,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 25),

                              // STATUS DI BAWAH MICROPHONE
                              AnimatedSwitcher(
                                duration: const Duration(
                                  milliseconds: 250,
                                ),
                                child: Text(
                                  _statusText,
                                  key: ValueKey(_statusText),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 25),

                        // CARD 2
                        Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 22,
                          ),
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(.15),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Balas (Teks ke suara)",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Text(
                                _voiceSettings.listenMode
                                    ? 'Suara aktif: ${_voiceSettings.selectedVoice.label}'
                                    : 'Listen Mode nonaktif (tidak ada suara)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _voiceSettings.listenMode
                                      ? const Color(0xFF007EDA)
                                      : const Color(0xFFC62828),
                                ),
                              ),

                              const SizedBox(height: 12),

                              // KOLOM BALASAN
                              TextField(
                                controller: _replyController,
                                minLines: 1,
                                maxLines: 4,
                                decoration: InputDecoration(
                                  hintText:
                                      "Ketik balasan kamu di sini...",
                                  border: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(15),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 18),

                              // TOMBOL SUARAKAN
                              SizedBox(
                                width: double.infinity,
                                height: 55,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _isSpeaking
                                        ? const Color(0xFFD9534F)
                                        : const Color(0xFF0067B8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(16),
                                    ),
                                  ),
                                  onPressed: _speakReply,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      // ICON SPEAKER / STOP DI KIRI
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            left: 8,
                                          ),
                                          child: Icon(
                                            _isSpeaking
                                                ? Icons.stop_circle_outlined
                                                : Icons.volume_up,
                                            color: Colors.white,
                                            size: 35,
                                          ),
                                        ),
                                      ),

                                      // TULISAN TETAP DI TENGAH
                                      Center(
                                        child: Text(
                                          _isSpeaking ? "HENTIKAN" : "SUARAKAN",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              // FRASE CEPAT
                              _loadingPhrases
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: [
                                        ..._quickPhrases
                                            .map((p) => _buildChip(p)),
                                        _buildAddPhraseChip(),
                                      ],
                                    ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 35),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // CHIP TAMBAH FRASE KUSTOM
  Widget _buildAddPhraseChip() {
    return InkWell(
      onTap: _showAddPhraseDialog,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF0067B8),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, color: Colors.white, size: 16),
            SizedBox(width: 4),
            Text(
              'Tambah',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddPhraseDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Frasa Cepat'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Contoh: Permisi, mau tanya',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              Navigator.pop(ctx);
              final result = await ApiService.addQuickPhrase(text);
              if (!mounted) return;
              if (result.success) {
                _loadQuickPhrases();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      result.errorMessage ?? 'Gagal menambah frasa.',
                    ),
                  ),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeletePhrase(_QuickPhraseItem item) async {
    if (!item.isCustom || item.id.isEmpty || _deletingPhrase) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Frasa'),
        content: Text('Hapus frasa "${item.text}" dari daftar cepat?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _deletingPhrase = true);
    final result = await ApiService.deleteQuickPhrase(item.id);
    if (!mounted) return;

    setState(() {
      _deletingPhrase = false;
      if (result.success) {
        _quickPhrases.removeWhere((p) => p.id == item.id);
      }
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.success
              ? 'Frasa "${item.text}" berhasil dihapus.'
              : (result.errorMessage ?? 'Gagal menghapus frasa.'),
        ),
      ),
    );
  }

  // CHIP FRASE CEPAT
  Widget _buildChip(_QuickPhraseItem item) {
    return InkWell(
      onTap: () => _selectPhrase(item.text),
      onLongPress: item.isCustom ? () => _confirmDeletePhrase(item) : null,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: EdgeInsets.only(
          left: 16,
          right: item.isCustom ? 10 : 16,
          top: 10,
          bottom: 10,
        ),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                item.text,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (item.isCustom) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _confirmDeletePhrase(item),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: Colors.black54,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
