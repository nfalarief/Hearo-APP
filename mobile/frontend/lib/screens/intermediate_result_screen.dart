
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
      backgroundColor: const Color(0xff0A84FF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;

            final titleHeight = screenHeight * 0.075;

            final resultAreaHeight =
                (screenHeight * 0.62).clamp(0.0, screenHeight * 0.68);

            final panelHeight =
                screenHeight - titleHeight - resultAreaHeight;

            final circleSize = resultAreaHeight * 0.53;
            final characterHeight = resultAreaHeight * 0.67;

            final medalSize =
                (screenWidth * 0.17).clamp(45.0, 68.0);

            // Card lebih pendek dan memiliki jarak dari panel putih.
            final cardHeight = resultAreaHeight * 0.37;
            final cardTop = resultAreaHeight - cardHeight - 20;

            // Posisi tulisan tetap seperti sebelumnya.
            final textOffset = resultAreaHeight * 0.04;

            final buttonHeight =
                (panelHeight * 0.25).clamp(38.0, 58.0);

            final buttonGap =
                (panelHeight * 0.08).clamp(8.0, 16.0);

            return Column(
              children: [
                // JUDUL
                SizedBox(
                  height: titleHeight,
                  child: Center(
                    child: Text(
                      'Latihan Selesai',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize:
                            (screenHeight * 0.029).clamp(17.0, 22.0),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                // AREA ILUSTRASI DAN CARD
                SizedBox(
                  width: double.infinity,
                  height: resultAreaHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      // LINGKARAN PUTIH
                      Positioned(
                        top: resultAreaHeight * 0.035,
                        child: Container(
                          width: circleSize,
                          height: circleSize,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.95),
                                blurRadius: 25,
                                spreadRadius: 8,
                              ),
                              BoxShadow(
                                color: Colors.white.withOpacity(0.55),
                                blurRadius: 45,
                                spreadRadius: 15,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // KARAKTER
                      Positioned(
                        top: resultAreaHeight * 0.04,
                        child: Image.asset(
                          'assets/images/level_up.png',
                          height: characterHeight,
                          fit: BoxFit.contain,
                        ),
                      ),

                      // CARD TRANSPARAN
                      Positioned(
                        top: cardTop,
                        left: screenWidth * 0.10,
                        right: screenWidth * 0.10,
                        height: cardHeight,
                        child: Container(
                          padding: EdgeInsets.fromLTRB(
                            screenWidth * 0.035,
                            medalSize * 0.85,
                            screenWidth * 0.035,
                            cardHeight * 0.025,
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

                          // TULISAN TETAP PADA POSISI SEBELUMNYA
                          child: Transform.translate(
                            offset: Offset(0, -textOffset),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'Level\nCleared!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize:
                                          (resultAreaHeight * 0.075)
                                              .clamp(17.0, 26.0),
                                      height: 1.15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                SizedBox(
                                  height: cardHeight * 0.045,
                                ),

                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'FAST LEARNER EARNED',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: const Color(0xff8CEBFF),
                                      fontSize:
                                          (resultAreaHeight * 0.038)
                                              .clamp(10.0, 14.0),
                                      letterSpacing: 1,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // MEDALI
                      Positioned(
                        top: cardTop - (medalSize * 0.45),
                        child: Container(
                          width: medalSize,
                          height: medalSize,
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
                              width: medalSize * 0.61,
                              height: medalSize * 0.61,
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
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.08,
                      vertical: screenHeight * 0.015,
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
                          color: const Color(0xffFFC629),
                          textColor: Colors.black,
                          onTap: () => _restart(context),
                          width: screenWidth * 0.76,
                          height: buttonHeight,
                          fontSize:
                              (screenHeight * 0.019).clamp(12.0, 15.0),
                        ),
                        SizedBox(height: buttonGap),
                        _buildButton(
                          text: 'EXIT',
                          color: const Color(0xffF52216),
                          onTap: () => _exit(context),
                          width: screenWidth * 0.76,
                          height: buttonHeight,
                          fontSize:
                              (screenHeight * 0.019).clamp(12.0, 15.0),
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
    required double fontSize,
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
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
