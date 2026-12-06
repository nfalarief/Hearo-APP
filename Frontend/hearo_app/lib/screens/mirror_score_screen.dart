
import 'package:flutter/material.dart';
import 'mirror_practice_screen.dart';
import 'noplay_screen.dart';
import '../services/api_service.dart';

class MirrorScoreScreen extends StatefulWidget {
  const MirrorScoreScreen({super.key});

  @override
  State<MirrorScoreScreen> createState() => _MirrorScoreScreenState();
}

class _MirrorScoreScreenState extends State<MirrorScoreScreen> {
  double _accuracy = 100;
  int _totalSessions = 1;

  @override
  void initState() {
    super.initState();
    _loadScore();
  }

  Future<void> _loadScore() async {
    final result = await ApiService.getGames(gameCode: 'mirror_practice');
    if (!mounted) return;
    if (result.success && result.data is List && (result.data as List).isNotEmpty) {
      final game = (result.data as List).first as Map<String, dynamic>;
      final scores = (game['scores'] as List?) ?? [];
      if (scores.isNotEmpty) {
        final latest = scores.first as Map<String, dynamic>;
        final acc = (latest['accuracyPercentage'] as num?)?.toDouble() ?? 100.0;
        setState(() {
          _accuracy = acc.clamp(0, 100);
          _totalSessions = scores.length;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xff0076CC);
    const Color darkBlue = Color(0xff102A43);
    const Color lightBlue = Color(0xff66E5FF);

    return Scaffold(
      backgroundColor: primaryBlue,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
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
                      size: 50,
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        "Mirror Practice",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 30),
                ],
              ),
            ),

            // KONTEN RINGKASAN
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 23),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Ringkasan latihan",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 17),

                    // KARTU AKURASI
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(19),
                      decoration: BoxDecoration(
                        color: darkBlue,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Akurasi latihan",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            "${_accuracy.round()}%",
                            style: const TextStyle(
                              color: lightBlue,
                              fontSize: 45,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // PROGRESS BAR
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              value: _accuracy / 100,
                              minHeight: 7,
                              backgroundColor: const Color(0xff40566B),
                              valueColor:
                                  const AlwaysStoppedAnimation<Color>(lightBlue),
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            "Level 1 • Selamat siang ($_totalSessions sesi tersimpan)",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // KARTU FOKUS BERIKUTNYA
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(19),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Fokus berikutnya",
                            style: TextStyle(
                              color: Color.fromARGB(255, 0, 0, 0),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 12),

                          Text(
                            "Selamat siang",
                            style: TextStyle(
                              color: Color.fromARGB(255, 0, 0, 0),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 12),

                          Text(
                            "Coba gerakkan tangan lebih perlahan dan "
                            "jaga seluruh tangan tetap terlihat oleh kamera.",
                            style: TextStyle(
                              color: Color(0xff424B54),
                              fontSize: 16,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // CATATAN PROTOTIPE
                    const Text(
                      "Contoh hasil prototipe, bukan penilaian kamera langsung.",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // TOMBOL BAGIAN BAWAH
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(23, 10, 23, 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ULANGI SESI
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const MirrorPracticeScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff087EDA),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Ulangi sesi",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // KEMBALI KE NOPLAY
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const NoPlayScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xffF4F8FC),
                        foregroundColor: darkBlue,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Kembali ke NOPlay",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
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
}
