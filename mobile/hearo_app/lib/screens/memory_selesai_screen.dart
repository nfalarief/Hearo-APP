import 'package:flutter/material.dart';
import 'memory_practice_screen.dart';
import 'memory_hasil_screen.dart';
import '../services/api_service.dart';

class MemorySelesaiScreen extends StatefulWidget {
  const MemorySelesaiScreen({super.key});

  @override
  State<MemorySelesaiScreen> createState() => _MemorySelesaiScreenState();
}

class _MemorySelesaiScreenState extends State<MemorySelesaiScreen> {
  @override
  void initState() {
    super.initState();
    ApiService.submitScore(
      gameCode: 'memory_practice',
      score: 100,
      accuracyPercentage: 100,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0076CC),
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
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const MemoryPracticeScreen(),
                        ),
                        (route) => false,
                      );
                    },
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

            // ILUSTRASI
            const SizedBox(height: 22),
            Image.asset(
              "assets/images/orang.png",
              width: 240,
              height: 300,
              fit: BoxFit.contain,
            ),

            // JUDUL
            const SizedBox(height: 8),
            const Text(
              "Latihan selesai",
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            // DESKRIPSI
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Text(
                "Sepuluh kata sudah kamu peragakan. "
                "Lihat ringkasan sesi dan lanjutkan berlatih.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ),

            const SizedBox(height: 18),

            // PROGRESS SELESAI
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 22),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                color: const Color(0xFF102A43),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                "10 dari 10 kata selesai",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const Spacer(),

            // TOMBOL BAWAH
            Container(
              margin: const EdgeInsets.fromLTRB(28, 10, 28, 15),
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  // LIHAT HASIL
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {                       
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MemoryHasilScreen(),
                          ),
                        );
                      },                      
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0076CC),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Lihat hasil",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // KEMBALI KE LATIHAN
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const MemoryPracticeScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF1F7FC),
                        foregroundColor: const Color(0xFF102A43),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Kembali ke latihan",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
