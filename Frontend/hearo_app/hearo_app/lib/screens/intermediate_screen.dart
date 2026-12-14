
import 'package:flutter/material.dart';
import 'intermediate_quiz1_screen.dart';
import 'learn_screen.dart';

class IntermediateScreen extends StatelessWidget {
  const IntermediateScreen({super.key});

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
              child: const Center(
                child: Text(
                  "Intermediate",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            /// KONTEN UTAMA
            Expanded(
              child: Stack(
                children: [
                  /// BACKGROUND PUTIH BAGIAN BAWAH
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.30,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(40),
                        ),
                      ),
                    ),
                  ),

                  /// KONTEN YANG BISA DI-SCROLL
                  SingleChildScrollView(
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          /// GAMBAR DAN LINGKARAN
                          SizedBox(
                            height: 320,
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              clipBehavior: Clip.none,
                              children: [
                                /// LINGKARAN PUTIH + BAYANGAN
                                Positioned(
                                  bottom: 45,
                                  child: Container(
                                    width: 250,
                                    height: 250,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.white.withOpacity(0.9),
                                          blurRadius: 55,
                                          spreadRadius: 18,
                                        ),
                                        BoxShadow(
                                          color: Colors.white.withOpacity(0.5),
                                          blurRadius: 80,
                                          spreadRadius: 25,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                /// GAMBAR KARAKTER
                                Image.asset(
                                  "assets/images/orang.png",
                                  height: 340,
                                  fit: BoxFit.contain,
                                ),
                              ],
                            ),
                          ),

                          /// KARTU INFORMASI - DINAIKKAN 20 PIXEL
                          Transform.translate(
                            offset: const Offset(0, -20),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 50),
                              padding: const EdgeInsets.symmetric(
                                vertical: 20,
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xff162B45),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 20,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  /// TULISAN DAN DETAIL NAIK 8 PIXEL
                                  Transform.translate(
                                    offset: const Offset(0, -8),
                                    child: Column(
                                      children: [
                                        const Text(
                                          "Intermediate",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        const Text(
                                          "Uji pemahaman isyaratmu.",
                                          style: TextStyle(
                                            color: Color.fromARGB(
                                              249,
                                              255,
                                              255,
                                              255,
                                            ),
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 15),

                                        _buildDetailRow("Jumlah soal", "2"),
                                        _buildDetailRow("Level", "1"),
                                        _buildDetailRow("Waktu", "±3 menit"),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 25),

                                  /// KOTAK PROGRESS
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xff455A7B),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      "PROGRESS 0%",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          /// TOMBOL START LEARNING
                          _buildButton(
                            "START LEARNING",
                            const Color(0xff0058BD),
                            const Color(0xff003F8A),
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const IntermediateQuiz1Screen(),
                                ),
                              );
                            },
                          ),

                          /// JARAK ANTARA KEDUA TOMBOL
                          const SizedBox(height: 30),

                          /// TOMBOL EXIT
                          _buildButton(
                            "EXIT",
                            const Color(0xffB42318),
                            const Color(0xff80170F),
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LearnScreen(),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 30),
                        ],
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Text(
            ":",
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// TOMBOL DENGAN EFEK TIMBUL 3D
  Widget _buildButton(
    String text,
    Color color,
    Color bottomColor,
    VoidCallback onTap,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 66,
      child: Stack(
        children: [
          /// LAPISAN BAWAH
          Positioned(
            top: 5,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 50),
              decoration: BoxDecoration(
                color: bottomColor,
                borderRadius: BorderRadius.circular(35),
              ),
            ),
          ),

          /// TOMBOL UTAMA
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 5,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 50),
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
