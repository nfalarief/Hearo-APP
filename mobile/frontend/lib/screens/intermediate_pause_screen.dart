
import 'package:flutter/material.dart';
import 'intermediate_screen.dart';
import 'learn_screen.dart';
import 'intermediate_quiz2_screen.dart';

class IntermediatePauseScreen extends StatelessWidget {
  const IntermediatePauseScreen({super.key});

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

  void _nextQuestion(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const IntermediateQuiz2Screen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0A84FF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;

            final visualHeight =
                (screenHeight * 0.66).clamp(420.0, 510.0);

            // Kotak diturunkan agar sejajar dengan bagian bawah karakter.
            final cardTop = visualHeight * 0.59;

            // Medali mengikuti kotak dengan jarak yang tetap.
            final medalTop = cardTop - 20;

            return Column(
              children: [
                const SizedBox(height: 24),

                const Text(
                  'Jawaban benar',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: visualHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      // Lingkaran putih bercahaya.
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

                      // Karakter berada di belakang kotak.
                      Positioned(
                        top: 28,
                        child: Image.asset(
                          'assets/images/level_up.png',
                          height: visualHeight * 0.59,
                          fit: BoxFit.contain,
                        ),
                      ),

                      // Kotak transparan menutupi bagian bawah karakter.
                      Positioned(
                        top: cardTop - 25,
                        height: visualHeight * 0.39 + 25,                        
                        left: screenWidth * 0.10,
                        right: screenWidth * 0.10,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(
                            15, 58, 15, 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xff07558A)
                                .withOpacity(0.68),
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
                                padding: const EdgeInsets.only(top: 20),
                                child: Text(
                                  'Jawaban \nbenar!',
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
                                  color: Color(0xff8CEBFF),
                                  fontSize: 16,
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Medali berada di depan kotak.
                      Positioned(
                        top: medalTop,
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

                // Panel putih dan tombol.
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(
                      0, 16, 0, 12,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(35),
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildButton(
                          text: 'SOAL BERIKUTNYA',
                          color: const Color(0xff006FD6),
                          onTap: () => _nextQuestion(context),
                          width: screenWidth * 0.76,
                        ),

                        const SizedBox(height: 12),

                        _buildButton(
                          text: 'RESTART',
                          color: const Color(0xffFFC629),
                          textColor: Colors.black,
                          onTap: () => _restart(context),
                          width: screenWidth * 0.76,
                        ),

                        const SizedBox(height: 12),

                        _buildButton(
                          text: 'EXIT',
                          color: const Color(0xffF52216),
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

  Widget _buildButton({
    required String text,
    required Color color,
    Color textColor = Colors.white,
    required VoidCallback onTap,
    required double width,
  }) {
    return SizedBox(
      width: width,
      height: 60,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          elevation: 3,
          shadowColor: Colors.black.withOpacity(0.25),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: const StadiumBorder(),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
