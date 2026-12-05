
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
            final screenHeight = constraints.maxHeight;

            final gifAreaHeight =
                (screenHeight * 0.32).clamp(190.0, 260.0);

            return Column(
              children: [
                const SizedBox(height: 8),

                // HEADER
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        "Intermediate",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 23,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        "1/2",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 5),

                // PROGRESS BAR
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: LinearProgressIndicator(
                          value: 0.0,
                          minHeight: 25,
                          backgroundColor: const Color(0xff3695D0),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFA7B0BC),
                          ),
                        ),
                      ),
                      const Text(
                        "PROGRESS 0%",
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // GIF DAN LINGKARAN PUTIH
                SizedBox(
                  width: double.infinity,
                  height: gifAreaHeight + 35,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // LINGKARAN PUTIH DAN GLOW
                      Container(
                        width: gifAreaHeight * 0.92,
                        height: gifAreaHeight * 0.92,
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

                      // GIF DIPERBESAR, DIGESER, DAN DIPERLANCAR
                      Transform.translate(
                        offset: const Offset(-25, 20),
                        child: Transform.scale(
                          scale: 1.48,
                          child: SizedBox(
                            width: gifAreaHeight * 0.99,
                            height: gifAreaHeight * 0.99,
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

                const SizedBox(height: 18),

                // PERTANYAAN
                Container(
                  width: 235,
                  height: 52,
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
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 26),

                // PANEL PUTIH PILIHAN JAWABAN
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(22, 12, 22, 10),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                    ),
                    child: Column(
                      children: [
                        // TEKS PETUNJUK
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            getInstructionText(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: getInstructionColor(),
                            ),
                          ),
                        ),

                        // PILIHAN JAWABAN
                        ...List.generate(options.length, (index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(11),
                              onTap: () => checkAnswer(index),
                              child: AnimatedContainer(
                                duration:
                                    const Duration(milliseconds: 250),
                                height: 48,
                                decoration: BoxDecoration(
                                  color: getOptionColor(index),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Row(
                                  children: [
                                    const SizedBox(width: 11),
                                    CircleAvatar(
                                      radius: 15,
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
                                        style: const TextStyle(
                                          fontSize: 14,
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

                        // TOMBOL COBA LAGI / LANJUTKAN
                        if (answered)
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton(
                              onPressed: isCorrect
                                  ? continueToPause
                                  : retryAnswer,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xff0872C5),
                                foregroundColor: Colors.white,
                                elevation: 0,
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
