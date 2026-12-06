
import 'package:flutter/material.dart';
import 'voice_panduan_screen.dart';
import '../services/api_service.dart';

class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  final TextEditingController _replyController =
      TextEditingController();

  // STATUS MIKROFON
  bool _isListening = true;
  String _statusText = "Sedang mendengarkan.....";

  // QUICK PHRASES dari API
  List<String> _quickPhrases = [];
  bool _loadingPhrases = false;

  @override
  void initState() {
    super.initState();
    _loadQuickPhrases();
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
              .map((e) => (e['phraseText'] ?? e['phrase'] ?? '').toString())
              .where((s) => s.isNotEmpty)
              .toList();
          if (_quickPhrases.isEmpty) {
            _quickPhrases = ['Terimakasih', 'Sama-sama', 'Ok', 'Sampai nanti', 'Saya', 'Kamu'];
          }
        } else {
          // Fallback ke data statis jika API gagal
          _quickPhrases = ['Terimakasih', 'Sama-sama', 'Ok', 'Sampai nanti', 'Saya', 'Kamu'];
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

  // MENGUBAH STATUS MIKROFON
  void _toggleMicrophone() {
    setState(() {
      _isListening = !_isListening;

      if (_isListening) {
        _statusText = "Sedang mendengarkan.....";
      } else {
        _statusText = "Mikrofon dijeda";
      }
    });
  }

  // SIMULASI TOMBOL SUARAKAN
  void _simulateAudio() {
    setState(() {
      _statusText =
          "Simulasi audio saja, tidak ada pemutaran langsung";
    });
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
                              const Text(
                                "Halo, Apa kabar?\nKamu mau pesan apa?",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 35),

                              // TOMBOL MICROPHONE
                              GestureDetector(
                                onTap: _toggleMicrophone,
                                child: Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0067B8),
                                    borderRadius: BorderRadius.circular(35),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(.2),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    _isListening ? Icons.mic : Icons.mic_off,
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

                              const SizedBox(height: 15),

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
                                    backgroundColor:
                                        const Color(0xFF0067B8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(16),
                                    ),
                                  ),
                                  onPressed: _simulateAudio,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: const [
                                      // ICON SPEAKER DI KIRI
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            left: 8,
                                          ),
                                          child: Icon(
                                            Icons.volume_up,
                                            color: Colors.white,
                                            size: 35,
                                          ),
                                        ),
                                      ),

                                      // TULISAN TETAP DI TENGAH
                                      Center(
                                        child: Text(
                                          "SUARAKAN",
                                          style: TextStyle(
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

  // CHIP FRASE CEPAT
  Widget _buildChip(String text) {
    return InkWell(
      onTap: () => _selectPhrase(text),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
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
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
