
import 'package:flutter/material.dart';
import 'advanced_result_screen.dart';

class AdvancedSpoExplanationScreen extends StatelessWidget {
  final int level;

  const AdvancedSpoExplanationScreen({
    super.key,
    this.level = 1,
  });

  static const Color subjectColor = Color(0xFF087EDA);
  static const Color predicateColor = Color(0xFFB77900);
  static const Color objectColor = Color(0xFF16834A);

  void continueToResult(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AdvancedResultScreen(
          level: level,
        ),
      ),
    );
  }

  Widget buildExplanationItem({
    required String letter,
    required String word,
    required String description,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: color.withOpacity(0.5),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              letter,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$letter - $word',
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: Color(0xff263238),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0A84FF),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),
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
                  const Expanded(
                    child: Text(
                      'Penjelasan S-P-O',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // KONTEN
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(22, 25, 22, 15),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.menu_book_rounded,
                        color: Color(0xff087EDA),
                        size: 55,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Mengenal Pola Kalimat S-P-O',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xff162B45),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Kalimat S-P-O terdiri dari Subjek, Predikat, '
                        'dan Objek. Setiap bagian memiliki fungsi '
                        'yang berbeda dalam sebuah kalimat.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 22),

                      // CONTOH KALIMAT
                      Container(
                        padding: const EdgeInsets.all(17),
                        decoration: BoxDecoration(
                          color: const Color(0xffF1F6FB),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'CONTOH KALIMAT',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 12),
                            RichText(
                              textAlign: TextAlign.center,
                              text: const TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Ibu ',
                                    style: TextStyle(
                                      color: subjectColor,
                                      fontSize: 23,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'memasak ',
                                    style: TextStyle(
                                      color: predicateColor,
                                      fontSize: 23,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'nasi.',
                                    style: TextStyle(
                                      color: objectColor,
                                      fontSize: 23,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // PENJELASAN S-P-O
                      buildExplanationItem(
                        letter: 'S',
                        word: 'Subjek',
                        description:
                            'Ibu adalah orang yang melakukan kegiatan '
                            'atau tindakan dalam kalimat.',
                        color: subjectColor,
                      ),
                      buildExplanationItem(
                        letter: 'P',
                        word: 'Predikat',
                        description:
                            'Memasak adalah kegiatan atau tindakan '
                            'yang dilakukan oleh subjek.',
                        color: predicateColor,
                      ),
                      buildExplanationItem(
                        letter: 'O',
                        word: 'Objek',
                        description:
                            'Nasi adalah sesuatu yang menjadi sasaran '
                            'atau dikenai tindakan.',
                        color: objectColor,
                      ),

                      const SizedBox(height: 8),

                      // POLA KALIMAT
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xff162B45),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Column(
                          children: [
                            Text(
                              'INGAT POLANYA!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 9),
                            Text(
                              'SUBJEK  →  PREDIKAT  →  OBJEK',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () => continueToResult(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff0872C5),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'LANJUTKAN',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
