
import 'package:flutter/material.dart';
import 'package:gif_view/gif_view.dart';
import 'intermediate_result_screen.dart';
import '../services/api_service.dart';

class IntermediateQuiz2Screen extends StatefulWidget {
  const IntermediateQuiz2Screen({super.key});

  @override
  State<IntermediateQuiz2Screen> createState() =>
      _IntermediateQuiz2ScreenState();
}

class _IntermediateQuiz2ScreenState
    extends State<IntermediateQuiz2Screen> {
  int? selectedAnswer;
  bool answered = false;
  bool isCorrect = false;

  // Jawaban benar: opsi C
  final int correctAnswer = 2;

  final List<String> options = [
    "Nama saya",
    "Kenapa saya?",
    "Siapa namamu?",
    "Perkenalkan saya",
  ];

  Future<void> checkAnswer(int index) async {
    if (answered) return;

    setState(() {
      selectedAnswer = index;
      answered = true;
      isCorrect = index == correctAnswer;
    });

    final result = await ApiService.submitQuiz(
      lessonId: 'quiz-intermediate-2',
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

  void continueToResult() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const IntermediateResultScreen(),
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
            final screenWidth = constraints.maxWidth;

            // Ukuran responsif
            final headerHeight = screenHeight * 0.065;
            final progressHeight =
                (screenHeight * 0.035).clamp(18.0, 25.0);
            final gifAreaHeight =
                (screenHeight * 0.27).clamp(125.0, 215.0);
            final questionHeight =
                (screenHeight * 0.065).clamp(40.0, 52.0);

            final circleSize = gifAreaHeight * 0.92;
            final gifSize = gifAreaHeight * 0.99;

            final answerHeight =
                (screenHeight * 0.055).clamp(36.0, 48.0);
            final answerSpacing =
                (screenHeight * 0.012).clamp(5.0, 9.0);
            final buttonHeight =
                (screenHeight * 0.055).clamp(38.0, 46.0);

            return Column(
              children: [
                // HEADER
                SizedBox(
                  height: headerHeight,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.035,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          "Intermediate",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize:
                                (screenHeight * 0.029).clamp(18.0, 23.0),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          "2/2",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize:
                                (screenHeight * 0.024).clamp(15.0, 19.0),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // PROGRESS BAR
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.065,
                  ),
                  child: SizedBox(
                    height: progressHeight,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: LinearProgressIndicator(
                            value: 0.5,
                            minHeight: progressHeight,
                            backgroundColor: const Color(0xff3695D0),
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(
                              Color(0xFFA7B0BC),
                            ),
                          ),
                        ),
                        Text(
                          "PROGRESS 50%",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize:
                                (screenHeight * 0.015).clamp(9.0, 12.0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: screenHeight * 0.018),

                // GIF DAN LINGKARAN PUTIH
                SizedBox(
                  width: double.infinity,
                  height: gifAreaHeight + screenHeight * 0.025,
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
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                            BoxShadow(
                              color: Colors.white.withOpacity(0.65),
                              blurRadius: 45,
                              spreadRadius: 17,
                            ),
                            BoxShadow(
                              color: Colors.white.withOpacity(0.30),
                              blurRadius: 65,
                              spreadRadius: 23,
                            ),
                          ],
                        ),
                      ),

                      Transform.translate(
                        offset: Offset(
                          -screenWidth * 0.025,
                          screenHeight * 0.018,
                        ),
                        child: Transform.scale(
                          scale: 1.48,
                          child: SizedBox(
                            width: gifSize,
                            height: gifSize,
                            child: GifView.asset(
                              "assets/images/intermediate2.gif",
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

                SizedBox(height: screenHeight * 0.012),

                // PERTANYAAN
                Container(
                  width: screenWidth * 0.62,
                  height: questionHeight,
                  decoration: BoxDecoration(
                    color: const Color(0xffF2FAFF).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: Colors.black,
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      "Apa arti isyarat ini?",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize:
                            (screenHeight * 0.021).clamp(13.0, 17.0),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: screenHeight * 0.018),

                // PANEL PUTIH PILIHAN JAWABAN
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      screenWidth * 0.055,
                      screenHeight * 0.012,
                      screenWidth * 0.055,
                      screenHeight * 0.01,
                    ),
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
                          padding: EdgeInsets.only(
                            bottom: answerSpacing,
                          ),
                          child: Text(
                            getInstructionText(),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: TextStyle(
                              fontSize:
                                  (screenHeight * 0.015).clamp(10.0, 12.0),
                              fontWeight: FontWeight.w600,
                              color: getInstructionColor(),
                            ),
                          ),
                        ),

                        // PILIHAN JAWABAN
                        ...List.generate(options.length, (index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: answerSpacing,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(11),
                              onTap: () => checkAnswer(index),
                              child: AnimatedContainer(
                                duration:
                                    const Duration(milliseconds: 250),
                                height: answerHeight,
                                decoration: BoxDecoration(
                                  color: getOptionColor(index),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: screenWidth * 0.025,
                                    ),
                                    CircleAvatar(
                                      radius:
                                          (answerHeight * 0.31).clamp(
                                        11.0,
                                        15.0,
                                      ),
                                      backgroundColor:
                                          const Color(0xff383838),
                                      child: Text(
                                        String.fromCharCode(65 + index),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize:
                                              (answerHeight * 0.25).clamp(
                                            9.0,
                                            12.0,
                                          ),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: screenWidth * 0.03,
                                    ),
                                    Expanded(
                                      child: Text(
                                        options[index],
                                        style: TextStyle(
                                          fontSize:
                                              (screenHeight * 0.017).clamp(
                                            11.0,
                                            14.0,
                                          ),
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
                            height: buttonHeight,
                            child: ElevatedButton(
                              onPressed: isCorrect
                                  ? continueToResult
                                  : retryAnswer,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xff0872C5),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              ),
                              child: Text(
                                isCorrect ? "Lanjutkan" : "Coba lagi",
                                style: TextStyle(
                                  fontSize:
                                      (screenHeight * 0.017).clamp(
                                    11.0,
                                    14.0,
                                  ),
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
