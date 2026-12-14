
import 'package:flutter/material.dart';
import 'package:gif_view/gif_view.dart';
import 'intermediate_pause_screen.dart';
import '../services/api_service.dart';

class IntermediateQuiz1Screen extends StatefulWidget {
  const IntermediateQuiz1Screen({super.key});

  @override
  State<IntermediateQuiz1Screen> createState() =>
      _IntermediateQuiz1ScreenState();
}

class _IntermediateQuiz1ScreenState
    extends State<IntermediateQuiz1Screen> {
  int? selectedAnswer;
  bool answered = false;
  bool isCorrect = false;

  final int correctAnswer = 0;

  final List<String> options = [
    "Selamat Siang",
    "Selamat Pagi",
    "Selamat Sore",
    "Selamat Malam",
  ];

  Future<void> checkAnswer(int index) async {
    if (answered) return;

    setState(() {
      selectedAnswer = index;
      answered = true;
      isCorrect = index == correctAnswer;
    });

    final result = await ApiService.submitQuiz(
      lessonId: 'quiz-intermediate-1',
      userAnswer: options[index],
    );

    if (mounted && result.success && result.data != null) {
      setState(() {
        isCorrect = result.data['isCorrect'] == true;
      });
    }
  }

  void retryAnswer() {
    setState(() {
      selectedAnswer = null;
      answered = false;
      isCorrect = false;
    });
  }

  void continueToPause() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const IntermediatePauseScreen(),
      ),
    );
  }

  Color getOptionColor(int index) {
    if (!answered) {
      return const Color(0xffC5CDD9);
    }

    if (index == correctAnswer) {
      return const Color(0xff55B957);
    }

    if (index == selectedAnswer && !isCorrect) {
      return const Color(0xffF44336);
    }

    return const Color(0xffC5CDD9);
  }

  String getInstructionText() {
    if (!answered) {
      return "Pilih satu jawaban.";
    }

    if (isCorrect) {
      return "Benar! Lanjutkan saat kamu siap.";
    }

    return "Belum tepat, jawaban benar ditandai hijau.";
  }

  Color getInstructionColor() {
    if (!answered) {
      return Colors.black87;
    }

    if (isCorrect) {
      return const Color(0xff269B45);
    }

    return const Color(0xffE53935);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0A84FF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            final width = constraints.maxWidth;

            // Ukuran dibuat berdasarkan tinggi layar.
            final headerHeight = height * 0.065;
            final progressHeight = height * 0.035;
            final gifAreaHeight = height * 0.285;
            final questionHeight = height * 0.065;

            final circleSize = (gifAreaHeight * 0.88)
                .clamp(130.0, 230.0);

            final gifSize = (gifAreaHeight * 0.90)
                .clamp(130.0, 230.0);

            return Column(
              children: [
                /// HEADER
                SizedBox(
                  height: headerHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 27,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          "Intermediate",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 21,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          "1/2",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                /// PROGRESS BAR
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: SizedBox(
                    height: progressHeight,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: const LinearProgressIndicator(
                            value: 0.0,
                            minHeight: 25,
                            backgroundColor: Color(0xff3695D0),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFFA7B0BC),
                            ),
                          ),
                        ),
                        const Text(
                          "PROGRESS 0%",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: height * 0.015),

                /// GIF DAN LINGKARAN
                SizedBox(
                  width: double.infinity,
                  height: gifAreaHeight,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: circleSize,
                        height: circleSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.95),
                              blurRadius: 35,
                              spreadRadius: 12,
                            ),
                            BoxShadow(
                              color: Colors.white.withOpacity(0.65),
                              blurRadius: 55,
                              spreadRadius: 22,
                            ),
                            BoxShadow(
                              color: Colors.white.withOpacity(0.30),
                              blurRadius: 75,
                              spreadRadius: 30,
                            ),
                          ],
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(-15, 10),
                        child: Transform.scale(
                          scale: 1.40,
                          child: SizedBox(
                            width: gifSize,
                            height: gifSize,
                            child: GifView.asset(
                              "assets/images/intermediate1.gif",
                              fit: BoxFit.contain,
                              frameRate: 24,
                              filterQuality: FilterQuality.low,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: height * 0.012),

                /// PERTANYAAN
                SizedBox(
                  height: questionHeight,
                  child: Center(
                    child: Container(
                      width: width * 0.62,
                      height: questionHeight * 0.85,
                      decoration: BoxDecoration(
                        color: const Color(0xff1688D4),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: const Color(0xff064B83),
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          "Apa arti isyarat ini?",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: height * 0.012),

                /// PANEL JAWABAN
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      width * 0.055,
                      height * 0.012,
                      width * 0.055,
                      height * 0.012,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                    ),
                    child: Column(
                      children: [
                        /// PETUNJUK
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: height * 0.012,
                          ),
                          child: Text(
                            getInstructionText(),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: TextStyle(
                              fontSize: height * 0.015,
                              fontWeight: FontWeight.w600,
                              color: getInstructionColor(),
                            ),
                          ),
                        ),

                        /// PILIHAN JAWABAN
                        ...List.generate(options.length, (index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: height * 0.009,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(11),
                              onTap: () => checkAnswer(index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                height: (height * 0.055).clamp(38.0, 48.0),
                                decoration: BoxDecoration(
                                  color: getOptionColor(index),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Row(
                                  children: [
                                    const SizedBox(width: 11),
                                    CircleAvatar(
                                      radius: 14,
                                      backgroundColor:
                                          const Color(0xff383838),
                                      child: Text(
                                        String.fromCharCode(65 + index),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 13),
                                    Expanded(
                                      child: Text(
                                        options[index],
                                        style: TextStyle(
                                          fontSize: height * 0.016,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                    if (answered &&
                                        index == correctAnswer)
                                      const Padding(
                                        padding: EdgeInsets.only(right: 12),
                                        child: Icon(
                                          Icons.check_circle,
                                          color: Colors.white,
                                          size: 21,
                                        ),
                                      ),
                                    if (answered &&
                                        index == selectedAnswer &&
                                        !isCorrect)
                                      const Padding(
                                        padding: EdgeInsets.only(right: 12),
                                        child: Icon(
                                          Icons.cancel,
                                          color: Colors.white,
                                          size: 21,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),

                        /// TOMBOL LANJUTKAN / COBA LAGI
                        if (answered) ...[
                          SizedBox(height: height * 0.005),
                          SizedBox(
                            width: double.infinity,
                            height: (height * 0.055).clamp(40.0, 46.0),
                            child: ElevatedButton(
                              onPressed: isCorrect
                                  ? continueToPause
                                  : retryAnswer,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xff0872C5),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              ),
                              child: Text(
                                isCorrect ? "Lanjutkan" : "Coba lagi",
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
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
}
