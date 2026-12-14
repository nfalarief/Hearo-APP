
import 'package:flutter/material.dart';
import 'intermediate_quiz1_screen.dart';

class IntermediateScreen extends StatelessWidget {
  final int level;

  const IntermediateScreen({
    super.key,
    this.level = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0076CC),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = constraints.maxHeight;
            final screenWidth = constraints.maxWidth;

            final headerHeight = screenHeight * 0.10;
            final imageHeight = screenHeight * 0.36;
            final circleSize = screenWidth * 0.58;
            final characterHeight = imageHeight * 0.98;
            final cardHorizontalMargin = screenWidth * 0.10;
            final buttonHorizontalMargin = screenWidth * 0.10;

            return Column(
              children: [
                /// HEADER
                SizedBox(
                  height: headerHeight,
                  child: Center(
                    child: Text(
                      "Intermediate",
                      style: const TextStyle(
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
                          height: screenHeight * 0.30,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(40),
                            ),
                          ),
                        ),
                      ),

                      /// KONTEN TANPA SCROLLING
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: screenHeight * 0.015,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            /// GAMBAR DAN LINGKARAN
                            SizedBox(
                              height: imageHeight,
                              width: double.infinity,
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                clipBehavior: Clip.none,
                                children: [
                                  /// LINGKARAN PUTIH
                                  Positioned(
                                    bottom: imageHeight * 0.08,
                                    child: Container(
                                      width: circleSize,
                                      height: circleSize,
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
                                    height: characterHeight,
                                    fit: BoxFit.contain,
                                  ),
                                ],
                              ),
                            ),

                            /// KARTU INFORMASI
                            Container(
                              margin: EdgeInsets.symmetric(
                                horizontal: cardHorizontalMargin,
                              ),
                              padding: EdgeInsets.symmetric(
                                vertical: screenHeight * 0.018,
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
                                mainAxisSize: MainAxisSize.min,
                                children: [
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
                                        const SizedBox(height: 12),

                                        _buildDetailRow(
                                          "Jumlah soal",
                                          "2",
                                        ),
                                        _buildDetailRow(
                                          "Level",
                                          "$level",
                                        ),
                                        _buildDetailRow(
                                          "Waktu",
                                          "±3 menit",
                                        ),
                                      ],
                                    ),
                                  ),

                                  SizedBox(height: screenHeight * 0.015),

                                  /// PROGRESS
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

                            /// TOMBOL
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildButton(
                                  "START LEARNING",
                                  const Color(0xff0058BD),
                                  buttonHorizontalMargin,
                                  () {
                                    if (level == 1) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const IntermediateQuiz1Screen(),
                                        ),
                                      );
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Soal untuk Level $level belum tersedia.',
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                  },
                                ),

                                SizedBox(height: screenHeight * 0.012),

                                _buildButton(
                                  "EXIT",
                                  const Color(0xffB42318),
                                  buttonHorizontalMargin,
                                  () {
                                    Navigator.pop(context);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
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

  Widget _buildButton(
    String text,
    Color color,
    double horizontalMargin,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        width: double.infinity,
        height: 55,
        margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
