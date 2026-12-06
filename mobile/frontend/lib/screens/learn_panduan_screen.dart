
import 'package:flutter/material.dart';

class LearnPanduanScreen extends StatefulWidget {
  const LearnPanduanScreen({super.key});

  @override
  State<LearnPanduanScreen> createState() =>
      _LearnPanduanScreenState();
}

class _LearnPanduanScreenState extends State<LearnPanduanScreen> {
  int currentPage = 0;

  static const Color buttonBlue = Color(0xFF0067B8);
  static const Color titleColor = Color(0xFF0C244A);
  static const Color lightBlue = Color(0xFFF2F8FD);

  static const String subtitle =
      'Belajar bertahap dengan materi dan latihan yang \nsudah ada.';

  static const String footnote =
      'Panduan ini tidak mengubah urutan materi, level, atau hasil latihan yang sudah tersedia.';

  final List<Map<String, String>> slides = [
    {
      'title': 'Pilih level belajarmu',
      'description':
          'Mulai dari Beginner untuk mengenal alfabet dan angka. Pilih Intermediate atau Advanced untuk mencoba latihan pemahaman..',
      'hint': 'Temukan: Beginner · Intermediate · Advanced',
    },
    {
      'title': 'Pelajari atau jawab soal',
      'description':
          'Pada materi dasar, geser kartu untuk melihat isyarat berikutnya. Pada latihan, baca pertanyaan dan pilih satu jawaban.',
      'hint': 'Temukan: Alfabet Isyarat · Angka Isyarat · pilihan jawaban',
    },
    {
      'title': 'Gunakan umpan balik',
      'description':
          'Periksa penanda benar atau belum tepat. Gunakan Lanjutkan atau Coba lagi, lalu tinjau hasil atau kembali ke daftar level.',
      'hint': 'Temukan: Lanjutkan · Coba lagi · EXIT',
    },
  ];

  void _nextPage() {
    if (currentPage < 2) {
      setState(() {
        currentPage++;
      });
    } else {
      Navigator.pop(context);
    }
  }

  void _previousPage() {
    if (currentPage > 0) {
      setState(() {
        currentPage--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final dialogHeight =
        (screenHeight * 0.76).clamp(0.0, 620.0).toDouble();

    final slide = slides[currentPage];

    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: SizedBox(
        width: 380,
        height: dialogHeight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(19, 48, 19, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'PANDUAN FITUR · ${currentPage + 1} / 3',
                    style: const TextStyle(
                      color: buttonBlue,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 2,
                      ),
                      child: Text(
                        'Tutup',
                        style: TextStyle(
                          color: buttonBlue,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 42),

              // JUDUL APLIKASI
              const Text(
                'Hearo Learn',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                subtitle,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 12),

              // PROGRESS SLIDE
              Row(
                children: List.generate(
                  3,
                  (index) => Expanded(
                    child: Container(
                      height: 4,
                      margin: EdgeInsets.only(
                        right: index == 2 ? 0 : 6,
                      ),
                      decoration: BoxDecoration(
                        color: currentPage == index
                            ? buttonBlue
                            : const Color(0xFFD9E7F2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),

              const Spacer(),

              // KARTU PENJELASAN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 15),
                decoration: BoxDecoration(
                  color: lightBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slide['title']!,
                      style: const TextStyle(
                        color: titleColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      slide['description']!,
                      style: const TextStyle(
                        color: Color(0xFF263B57),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      slide['hint']!,
                      style: const TextStyle(
                        color: buttonBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 17),

              // CATATAN
              const Text(
                footnote,
                style: TextStyle(
                  color: Color.fromARGB(255, 74, 72, 72),
                  fontSize: 11,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 12),

              // TOMBOL NAVIGASI
              Row(
                children: [
                  if (currentPage > 0) ...[
                    SizedBox(
                      width: 82,
                      height: 40,
                      child: OutlinedButton(
                        onPressed: _previousPage,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: buttonBlue,
                          side: const BorderSide(
                            color: Color(0xFFD5E4F1),
                          ),
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Kembali',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: SizedBox(
                      height: 40,
                      child: ElevatedButton(
                        onPressed: _nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          currentPage == 2
                              ? 'Mulai Hearo Learn'
                              : 'Lanjut',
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
            ],
          ),
        ),
      ),
    );
  }
}
