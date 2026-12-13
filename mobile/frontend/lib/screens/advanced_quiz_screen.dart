
import 'package:flutter/material.dart';
import 'package:gif_view/gif_view.dart';

import 'advanced_spo_explanation_screen.dart';
import '../services/api_service.dart';

class AdvancedQuizScreen extends StatefulWidget {
  final int level;

  const AdvancedQuizScreen({
    super.key,
    this.level = 1,
  });

  @override
  State<AdvancedQuizScreen> createState() => _AdvancedQuizScreenState();
}

class _AdvancedQuizScreenState extends State<AdvancedQuizScreen> {
  int? selectedAnswer;
  bool answered = false;
  bool isCorrect = false;
  bool isChecking = false;

  final int correctAnswer = 0;

  final List<String> options = [
    "Ibu memasak nasi",
    "Nasi memasak ibu",
    "Ibu nasi memasak",
    "Memasak nasi ibu",
  ];

  static const Color subjectColor = Color(0xFF087EDA);
  static const Color predicateColor = Color(0xFFB77900);
  static const Color objectColor = Color(0xFF16834A);

  Future<void> checkAnswer(int index) async {
    if (answered || isChecking) return;

    setState(() {
      selectedAnswer = index;
      answered = true;
      isCorrect = index == correctAnswer;
      isChecking = true;
    });

    try {
      final result = await ApiService.submitQuiz(
        lessonId: 'quiz-advanced-1',
        userAnswer: options[index],
      );

      if (!mounted) return;

      if (result.success && result.data != null) {
        setState(() {
          isCorrect = result.data['isCorrect'] == true;
        });
      }
    } catch (e) {
      debugPrint('Gagal mengirim jawaban: $e');
    } finally {
      if (mounted) {
        setState(() {
          isChecking = false;
        });
      }
    }
  }

  void retryAnswer() {
    setState(() {
      selectedAnswer = null;
      answered = false;
      isCorrect = false;
      isChecking = false;
    });
  }

  void continueToExplanation() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AdvancedSpoExplanationScreen(
          level: widget.level,
        ),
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

    if (isChecking) {
      return "Memeriksa jawaban...";
    }

    if (isCorrect) {
      return "Benar! Lanjutkan untuk mempelajari S-P-O.";
    }

    return "Belum tepat, jawaban benar ditandai hijau.";
  }

  Color getInstructionColor() {
    if (!answered) {
      return Colors.black87;
    }

    if (isChecking) {
      return const Color(0xff0872C5);
    }

    if (isCorrect) {
      return const Color(0xff269B45);
    }

    return const Color(0xffE53935);
  }

  Widget buildColoredOption(String sentence) {
    final words = sentence.split(' ');

    return RichText(
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        children: words.asMap().entries.map((entry) {
          final word = entry.value.toLowerCase();

          Color wordColor;

          if (word == 'ibu') {
            wordColor = subjectColor;
          } else if (word == 'memasak') {
            wordColor = predicateColor;
          } else {
            wordColor = objectColor;
          }

          return TextSpan(
            text:
                '${entry.value}${entry.key == words.length - 1 ? '' : ' '}',
            style: TextStyle(
              color: wordColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget buildOption(int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => checkAnswer(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: 47,
          decoration: BoxDecoration(
            color: getOptionColor(index),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const SizedBox(width: 10),
              CircleAvatar(
                radius: 14,
                backgroundColor: const Color(0xff383838),
                child: Text(
                  String.fromCharCode(65 + index),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Center(
                  child: buildColoredOption(options[index]),
                ),
              ),
              if (answered && index == correctAnswer)
                const Padding(
                  padding: EdgeInsets.only(right: 10),
                  child: Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              if (answered && index == selectedAnswer && !isCorrect)
                const Padding(
                  padding: EdgeInsets.only(right: 10),
                  child: Icon(
                    Icons.cancel,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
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
            final screenHeight = constraints.maxHeight;

            final gifAreaHeight =
                (screenHeight * 0.31).clamp(155.0, 215.0);

            return Column(
              children: [
                const SizedBox(height: 3),

                // HEADER
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: SizedBox(
                    height: 39,
                    child: Row(
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 38,
                            minHeight: 38,
                          ),
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 25,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          "Advanced",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 21,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          "1/1",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 5),

                // PROGRESS BAR
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: LinearProgressIndicator(
                          value: 0.0,
                          minHeight: 20,
                          backgroundColor: const Color(0xff3695D0),
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(
                            Color(0xFFA7B0BC),
                          ),
                        ),
                      ),
                      const Text(
                        "PROGRESS 0%",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // GIF DAN LINGKARAN PUTIH
                SizedBox(
                  width: double.infinity,
                  height: gifAreaHeight + 12,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: gifAreaHeight * 0.88,
                        height: gifAreaHeight * 0.88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.9),
                              blurRadius: 25,
                              spreadRadius: 8,
                            ),
                            BoxShadow(
                              color: Colors.white.withOpacity(0.5),
                              blurRadius: 40,
                              spreadRadius: 15,
                            ),
                          ],
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(17, 1),
                        child: Transform.scale(
                          scale: 1.35,
                          child: SizedBox(
                            width: gifAreaHeight * 0.90,
                            height: gifAreaHeight * 0.90,
                            child: GifView.asset(
                              "assets/images/advanced.gif",
                              fit: BoxFit.contain,
                              frameRate: 24,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // PERTANYAAN
                Container(
                  width: 225,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 242, 250, 255)
                        .withOpacity(0.15),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: Colors.black,
                      width: 1.3,
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      "Susun isyarat di atas\nmenjadi pola S-P-O!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // PANEL PUTIH TANPA SCROLL
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(18, 9, 18, 8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                    child: Column(
                      children: [
                        // KETERANGAN WARNA S-P-O
                        const Padding(
                          padding: EdgeInsets.only(bottom: 6),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 13,
                            runSpacing: 3,
                            children: [
                              _SpoColorLabel(
                                letter: 'S',
                                label: 'Subjek',
                                color: subjectColor,
                              ),
                              _SpoColorLabel(
                                letter: 'P',
                                label: 'Predikat',
                                color: predicateColor,
                              ),
                              _SpoColorLabel(
                                letter: 'O',
                                label: 'Objek',
                                color: objectColor,
                              ),
                            ],
                          ),
                        ),

                        // PETUNJUK
                        Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Text(
                            getInstructionText(),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: getInstructionColor(),
                            ),
                          ),
                        ),

                        // EMPAT PILIHAN JAWABAN
                        ...List.generate(
                          options.length,
                          (index) => buildOption(index),
                        ),

                        // TOMBOL
                        if (answered)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: isChecking
                                    ? null
                                    : (isCorrect
                                        ? continueToExplanation
                                        : retryAnswer),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xff0872C5),
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor:
                                      const Color(0xff0872C5)
                                          .withOpacity(0.6),
                                  elevation: 0,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(10),
                                  ),
                                ),
                                child: isChecking
                                    ? const SizedBox(
                                        width: 17,
                                        height: 17,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        isCorrect
                                            ? "Lanjut"
                                            : "Coba lagi",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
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

class _SpoColorLabel extends StatelessWidget {
  final String letter;
  final String label;
  final Color color;

  const _SpoColorLabel({
    required this.letter,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$letter = ',
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
