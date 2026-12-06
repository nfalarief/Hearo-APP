
import 'package:flutter/material.dart';

class NoPlayPanduanScreen extends StatefulWidget {
  const NoPlayPanduanScreen({super.key});

  @override
  State<NoPlayPanduanScreen> createState() =>
      _NoPlayPanduanScreenState();
}

class _NoPlayPanduanScreenState
    extends State<NoPlayPanduanScreen> {
  int currentPage = 0;

  static const Color buttonBlue = Color(0xFF0067B8);
  static const Color titleColor = Color(0xFF0C244A);
  static const Color lightBlue = Color(0xFFF2F8FD);

  static const String subtitle =
      'Latih komunikasi melalui dua mode yang sudah \ntersedia.';

  static const String footnote =
      'Akurasi dan hasil latihan adalah contoh prototipe, bukan penilaian kamera secara langsung.';

  final List<Map<String, String>> slides = [
    {
      'title': 'Pilih cara berlatih',
      'description':
          'Pilih Mirror Practice untuk meniru gerakan avatar, atau Memory Practice untuk memperagakan kata dari ingatan.',
      'hint': 'Temukan: Mirror Practice · Memory Practice · Mulai',
    },
    {
      'title': 'Ikuti petunjuk latihan',
      'description':
          'Baca ringkasan sebelum menekan PLAY. Ikuti avatar pada mode Mirror, atau baca kata lalu pilih Mulai peragaan pada mode Memory.',
      'hint': 'Temukan: PLAY · Mulai peragaan',
    },
    {
      'title': 'Tinjau dan coba kembali',
      'description':
          'Akhiri sesi melalui kontrol latihan. Lihat ringkasan hasil, ulangi latihan jika diperlukan, atau kembali ke NOPlay.',
      'hint': 'Temukan: Selesai latihan · Lihat hasil · Kembali ke NOPlay',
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
                      fontSize: 14,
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
                          fontSize: 14,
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
                'NOPlay',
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
                        color: Color.fromARGB(255, 3, 9, 18),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      slide['description']!,
                      style: const TextStyle(
                        color: Color.fromARGB(255, 0, 0, 0),
                        fontSize: 14,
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
                  fontSize: 12,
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
                              ? 'Mulai NOPlay'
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
