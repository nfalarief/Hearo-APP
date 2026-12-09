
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

            // Ukuran visual mengikuti tinggi layar.
            final titleHeight = screenHeight * 0.09;
            final visualHeight = screenHeight * 0.54;

            final circleSize = visualHeight * 0.55;
            final characterHeight = visualHeight * 0.59;

            final cardTop = visualHeight * 0.59;
            final cardHeight = visualHeight * 0.39 + 25;
            final medalTop = cardTop - 20;

            final cardHorizontalMargin = screenWidth * 0.10;
            final buttonWidth = screenWidth * 0.76;
            final buttonHeight = (screenHeight * 0.065)
                .clamp(42.0, 55.0);

            return Column(
              children: [
                /// JUDUL
                SizedBox(
                  height: titleHeight,
                  child: const Center(
                    child: Text(
                      'Jawaban benar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                /// KARAKTER, LINGKARAN, KARTU, DAN MEDALI
                SizedBox(
                  width: double.infinity,
                  height: visualHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      /// LINGKARAN PUTIH
                      Positioned(
                        top: visualHeight * 0.05,
                        child: Container(
                          width: circleSize,
                          height: circleSize,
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

                      /// KARAKTER
                      Positioned(
                        top: visualHeight * 0.055,
                        child: Image.asset(
                          'assets/images/level_up.png',
                          height: characterHeight,
                          fit: BoxFit.contain,
                        ),
                      ),

                      /// KARTU TRANSPARAN
                      Positioned(
                        top: cardTop - 25,
                        height: cardHeight,
                        left: cardHorizontalMargin,
                        right: cardHorizontalMargin,
                        child: Container(
                          padding: EdgeInsets.fromLTRB(
                            15,
                            visualHeight * 0.12,
                            15,
                            12,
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
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(
                                  top: visualHeight * 0.035,
                                ),
                                child: Text(
                                  'Jawaban \nbenar!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: (screenWidth * 0.07)
                                        .clamp(23.0, 28.0),
                                    height: 1.4,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(height: visualHeight * 0.035),
                              Text(
                                'FAST LEARNER EARNED',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: const Color(0xff8CEBFF),
                                  fontSize: (screenWidth * 0.04)
                                      .clamp(12.0, 16.0),
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      /// MEDALI
                      Positioned(
                        top: medalTop,
                        child: Container(
                          width: screenWidth * 0.17,
                          height: screenWidth * 0.17,
                          constraints: const BoxConstraints(
                            maxWidth: 70,
                            maxHeight: 70,
                            minWidth: 55,
                            minHeight: 55,
                          ),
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
                              width: screenWidth * 0.105,
                              height: screenWidth * 0.105,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                /// PANEL PUTIH DAN TOMBOL
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.only(
                      top: screenHeight * 0.025,
                      bottom: screenHeight * 0.015,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(35),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        _buildButton(
                          text: 'SOAL BERIKUTNYA',
                          color: const Color(0xff006FD6),
                          onTap: () => _nextQuestion(context),
                          width: buttonWidth,
                          height: buttonHeight,
                        ),

                        SizedBox(height: screenHeight * 0.015),

                        _buildButton(
                          text: 'RESTART',
                          color: const Color(0xffFFC629),
                          textColor: Colors.black,
                          onTap: () => _restart(context),
                          width: buttonWidth,
                          height: buttonHeight,
                        ),

                        SizedBox(height: screenHeight * 0.015),

                        _buildButton(
                          text: 'EXIT',
                          color: const Color(0xffF52216),
                          onTap: () => _exit(context),
                          width: buttonWidth,
                          height: buttonHeight,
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
    required double height,
  }) {
    return SizedBox(
      width: width,
      height: height,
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
