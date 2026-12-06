
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AngkaScreen extends StatefulWidget {
  const AngkaScreen({super.key});

  @override
  State<AngkaScreen> createState() => _AngkaScreenState();
}

class _AngkaScreenState extends State<AngkaScreen> {
  final PageController _pageController = PageController();
  int currentIndex = 0;
  final Set<int> _savedNumbers = {};

  @override
  void initState() {
    super.initState();
    _syncLessonsAndSave(0);
  }

  Future<void> _syncLessonsAndSave(int index) async {
    await ApiService.getLessons('beginner');
    await _saveNumberProgress(index);
  }

  Future<void> _saveNumberProgress(int index) async {
    final number = index + 1;
    if (number < 1 || number > 10 || _savedNumbers.contains(number)) return;
    _savedNumbers.add(number);
    await ApiService.submitProgress('lesson-number-$number');
  }

  final List<Map<String, String>> angka = [
    {
      "title": "Angka 1",
      "image": "assets/images/1.png",
      "Cara Membentuk Isyarat :":
          "Kepalkan tangan lalu angkat jari telunjuk ke atas.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :":
          "Pastikan jari telunjuk lurus dan jari lainnya tetap tertutup rapat.",
      "penggunaan :":
          "Digunakan untuk menunjukkan angka satu dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Angka 2",
      "image": "assets/images/2.png",
      "Cara Membentuk Isyarat :":
          "Angkat jari telunjuk dan jari tengah membentuk huruf “V”.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :":
          "Jaga jarak kedua jari agar terlihat jelas dan tidak terlalu rapat.",
      "penggunaan :":
          "Digunakan untuk menunjukkan angka dua dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Angka 3",
      "image": "assets/images/3.png",
      "Cara Membentuk Isyarat :":
          "Angkat jari telunjuk, jari tengah, dan ibu jari.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :":
          "Pastikan jari manis dan kelingking tetap terlipat agar tidak tertukar dengan angka lain.",
      "penggunaan :":
          "Digunakan untuk menunjukkan angka tiga dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Angka 4",
      "image": "assets/images/4.png",
      "Cara Membentuk Isyarat :":
          "Angkat empat jari kecuali ibu jari.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Rapatkan jari-jari agar bentuk angka terlihat jelas.",
      "penggunaan :":
          "Digunakan untuk menunjukkan angka empat dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Angka 5",
      "image": "assets/images/5.png",
      "Cara Membentuk Isyarat :": "Buka seluruh jari tangan.",
      "Posisi Tangan :": "Telapak menghadap ke depan.",
      "tips :":
          "Pastikan semua jari terbuka sempurna dan tidak menekuk.",
      "penggunaan :":
          "Digunakan untuk menunjukkan angka lima dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Angka 6",
      "image": "assets/images/6.png",
      "Cara Membentuk Isyarat :":
          "Sentuhkan ibu jari dengan jari kelingking, sementara tiga jari lainnya terbuka.",
      "Posisi Tangan :":
          "Telapak tangan menghadap ke depan atau sedikit miring.",
      "tips :":
          "Pastikan lingkaran antara ibu jari dan kelingking terlihat jelas.",
      "penggunaan :":
          "Digunakan untuk menunjukkan angka enam dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Angka 7",
      "image": "assets/images/7.png",
      "Cara Membentuk Isyarat :":
          "Sentuhkan ibu jari dengan jari manis, sementara jari lainnya terbuka.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :":
          "Jangan tertukar dengan angka enam atau delapan, perhatikan jari yang menyentuh ibu jari.",
      "penggunaan :":
          "Digunakan untuk menunjukkan angka tujuh dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Angka 8",
      "image": "assets/images/8.png",
      "Cara Membentuk Isyarat :":
          "Sentuhkan ibu jari dengan jari tengah, sementara jari lainnya terbuka.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :":
          "Pastikan bentuk lingkaran terlihat jelas agar mudah dibedakan.",
      "penggunaan :":
          "Digunakan untuk menunjukkan angka delapan dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Angka 9",
      "image": "assets/images/9.png",
      "Cara Membentuk Isyarat :":
          "Sentuhkan ibu jari dengan jari telunjuk membentuk lingkaran, sementara tiga jari lainnya terbuka.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :":
          "Jaga posisi lingkaran tetap jelas dan tidak terlalu kecil.",
      "penggunaan :":
          "Digunakan untuk menunjukkan angka sembilan dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Angka 10",
      "image": "assets/images/10.png",
      "Cara Membentuk Isyarat :":
          "Kepalkan tangan lalu angkat ibu jari ke atas.",
      "Posisi Tangan :":
          "Tangan dapat digerakkan sedikit ke samping atau digoyangkan.",
      "tips :":
          "Gerakan kecil pada ibu jari membantu membedakan angka sepuluh dengan simbol lain.",
      "penggunaan :":
          "Digunakan untuk menunjukkan angka sepuluh dalam Bahasa Isyarat Indonesia."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF087EDA),
      body: SafeArea(
        child: Column(
          children: [
            /// HEADER
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Angka Isyarat',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 30),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: angka.length,
                          onPageChanged: (index) {
                            setState(() {
                              currentIndex = index;
                            });
                            _saveNumberProgress(index);
                          },
                          itemBuilder: (context, index) {
                            return _buildAngkaPage(
                              angka[index],
                              index,
                            );
                          },
                        ),
                      ),
                      _buildBottomNavigation(),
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

  Widget _buildAngkaPage(Map<String, String> item, int index) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = constraints.maxHeight;
        final imageSize =
            (availableHeight * 0.39).clamp(175.0, 260.0).toDouble();

        return Column(
          children: [
            const SizedBox(height: 12),

            const Text(
              'Angka Isyarat SIBI',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 3),

            const Text(
              'Pelajari angka 1-10 langkah demi langkah\n'
              'Geser kartu atau ketuk tombol di bawah.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 20),

            /// GAMBAR ANGKA
            Container(
              width: imageSize,
              height: imageSize * 0.80,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF087EDA),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Center(
                    child: Text(
                      '${index + 1} / ${angka.length}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Expanded(
                    child: Center(
                      child: Transform.scale(
                        scale: 0.90,
                        child: Image.asset(
                          item['image']!,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            /// KARTU PENJELASAN
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: 17,
                    left: 16,
                    right: 16,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 22, 14, 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5FAFF),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.grey.shade300,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 12,
                            spreadRadius: 1,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            item['title']!,
                            style: const TextStyle(
                              color: Color(0xFF162B45),
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  _buildExplanationSection(
                                    'Cara Membentuk Isyarat :',
                                    item['Cara Membentuk Isyarat :']!,
                                  ),
                                  const SizedBox(height: 10),
                                  _buildExplanationSection(
                                    'Posisi Tangan :',
                                    item['Posisi Tangan :']!,
                                  ),
                                  const SizedBox(height: 10),
                                  _buildExplanationSection(
                                    'Tips :',
                                    item['tips :']!,
                                  ),
                                  const SizedBox(height: 10),
                                  _buildExplanationSection(
                                    'Penggunaan :',
                                    item['penggunaan :']!,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  /// LABEL PENJELASAN
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 150,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF087EDA),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          'PENJELASAN',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// TEKS PENJELASAN
  Widget _buildExplanationSection(String title, String description) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF162B45),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description.trim(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  /// NAVIGASI DAN INDIKATOR
  Widget _buildBottomNavigation() {
    return Container(
      color: const Color(0xFFF4F6FA),
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              SizedBox(
                width: 88,
                height: 34,
                child: currentIndex > 0
                    ? TextButton(
                        onPressed: () {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          foregroundColor: const Color(0xFF087EDA),
                        ),
                        child: const Text(
                          'Sebelum',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : const SizedBox(),
              ),
              Expanded(
                child: Text(
                  'Angka ${currentIndex + 1} - ${currentIndex + 1} / ${angka.length}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF162B45),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(
                width: 88,
                height: 34,
                child: TextButton(
                  onPressed: currentIndex < angka.length - 1
                      ? () {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      : null,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    foregroundColor: const Color(0xFF087EDA),
                  ),
                  child: const Text(
                    'Lanjut',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              angka.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: currentIndex == index ? 13 : 5,
                height: 5,
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(
                  color: currentIndex == index
                      ? const Color(0xFF087EDA)
                      : Colors.black26,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
