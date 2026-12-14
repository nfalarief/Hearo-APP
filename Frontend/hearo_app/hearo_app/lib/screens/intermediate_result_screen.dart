import 'dart:ui';

import 'package:flutter/material.dart';
import 'intermediate_screen.dart';
import 'learn_screen.dart';

class IntermediateResultScreen extends StatelessWidget {
  const IntermediateResultScreen({super.key});

  void _restart(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const IntermediateScreen(),
      ),
      (route) => false,
    );
  }

  void _exit(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LearnScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff007EDA),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;

            final visualHeight =
                (screenHeight * 0.66).clamp(420.0, 510.0);

            const double cardOffset = 30;

            final cardTop = visualHeight * 0.59;
            final medalTop = cardTop - 20;

            return Column(
              children: [
                const SizedBox(height: 24),

                // JUDUL
                const Text(
                  'Latihan Selesai',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                // ILUSTRASI DAN KARTU HASIL
                SizedBox(
                  width: double.infinity,
                  height: visualHeight + cardOffset + 35,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      // LINGKARAN PUTIH BERCAHAYA
                      Positioned(
                        top: 25,
                        child: Container(
                          width: visualHeight * 0.55,
                          height: visualHeight * 0.55,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.95),
                                blurRadius: 32,
                                spreadRadius: 12,
                              ),
                              BoxShadow(
                                color: Colors.white.withOpacity(0.65),
                                blurRadius: 60,
                                spreadRadius: 25,
                              ),
                              BoxShadow(
                                color: Colors.white.withOpacity(0.30),
                                blurRadius: 85,
                                spreadRadius: 35,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // KARAKTER TETAP DI POSISI AWAL
                      Positioned(
                        top: 28,
                        child: Image.asset(
                          'assets/images/level_up.png',
                          height: visualHeight * 0.59,
                          fit: BoxFit.contain,
                        ),
                      ),

                      // KARTU GLASSMORPHISM
                      Positioned(
                        top: cardTop - 25 + cardOffset,
                        height: visualHeight * 0.39 + 25,
                        left: screenWidth * 0.10,
                        right: screenWidth * 0.10,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(25),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(
                              sigmaX: 20,
                              sigmaY: 20,
                            ),
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(
                                15, 58, 15, 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xff323537)
                                    .withOpacity(0.40),
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.16),
                                  width: 1,
                                ),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(top: 20),
                                    child: Text(
                                      'Level\nCleared!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        height: 1.4,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                  Text(
                                    'FAST LEARNER EARNED',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0xff5DE6FF),
                                      fontSize: 16,
                                      letterSpacing: 1,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // MEDALI
                      Positioned(
                        top: medalTop + cardOffset,
                        child: Container(
                          width: 70,
                          height: 70,
                          decoration: const BoxDecoration(
                            color: Color(0xffFFDA32),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 5,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Image.asset(
                              'assets/images/medali.png',
                              width: 43,
                              height: 43,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // PANEL PUTIH DAN TOMBOL
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(
                      0, 15, 0, 8,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(40),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildButton(
                          text: 'RESTART',
                          color: const Color(0xffFFC72C),
                          bottomColor: const Color(0xffC58D00),
                          textColor: Colors.black,
                          onTap: () => _restart(context),
                          width: screenWidth * 0.76,
                        ),

                        const SizedBox(height: 12),

                        _buildButton(
                          text: 'EXIT',
                          color: const Color(0xffF20000),
                          bottomColor: const Color(0xffB80000),
                          onTap: () => _exit(context),
                          width: screenWidth * 0.76,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // TOMBOL DENGAN EFEK TIMBUL 3D
  Widget _buildButton({
    required String text,
    required Color color,
    required Color bottomColor,
    Color textColor = Colors.white,
    required VoidCallback onTap,
    required double width,
  }) {
    return SizedBox(
      width: width,
      height: 66,
      child: Stack(
        children: [
          // LAPISAN BAWAH
          Positioned(
            top: 5,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: bottomColor,
                borderRadius: BorderRadius.circular(35),
              ),
            ),
          ),

          // TOMBOL UTAMA
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 5,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: textColor,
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
        ],
      ),
    );
  }
}
