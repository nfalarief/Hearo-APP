
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AlphabetScreen extends StatefulWidget {
  const AlphabetScreen({super.key});

  @override
  State<AlphabetScreen> createState() => _AlphabetScreenState();
}

class _AlphabetScreenState extends State<AlphabetScreen> {
  final PageController _pageController = PageController();
  int currentIndex = 0;
  final Set<String> _savedLetters = {};

  @override
  void initState() {
    super.initState();
    _syncLessonsAndSave(0);
  }

  Future<void> _syncLessonsAndSave(int index) async {
    await ApiService.getLessons('beginner');
    await _saveAlphabetProgress(index);
  }

  Future<void> _saveAlphabetProgress(int index) async {
    if (index < 0 || index >= 26) return;
    final letter = String.fromCharCode(65 + index);
    if (_savedLetters.contains(letter)) return;
    _savedLetters.add(letter);
    await ApiService.submitProgress('lesson-alphabet-$letter');
  }

  final List<Map<String, String>> alphabet = [
    {
      "title": "Huruf A",
      "image": "assets/images/a.png",
      "Cara Membentuk Isyarat :": "Kepalkan tangan kanan dengan posisi ibu jari berada tegak lurus di samping jari telunjuk.",
      "Posisi Tangan :": "Posisi tangan menghadap ke depan.",
      "tips :": "Jangan masukkan ibu jari ke dalam kepalan agar tidak tertukar dengan huruf “S”.",
      "penggunaan :": "Huruf A digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf B",
      "image": "assets/images/b.png",
      "Cara Membentuk Isyarat :": "Buka telapak tangan dengan keempat jari rapat mengarah ke atas lalu tekuk ibu jari ke depan telapak tangan.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Pastikan jari-jari sangat rapat agar terlihat seperti dinding datar.",
      "penggunaan :": "Huruf B digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf C",
      "image": "assets/images/c.png",
      "Cara Membentuk Isyarat :": "Lengkungkan keempat jari dan ibu jari hingga membentuk lengkungan setengah lingkaran.",
      "Posisi Tangan :": "Tangan menyamping sehingga bentuk C terlihat jelas dari sisi lawan bicara.",
      "tips :": "Bayangkan kamu sedang memegang gelas besar.",
      "penggunaan :": "Huruf C digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf D",
      "image": "assets/images/d.png",
      "Cara Membentuk Isyarat :": "Angkat jari telunjuk lurus ke atas sementara ujung ibu jari bertemu dengan ujung jari tengah manis dan kelingking.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan/samping sedikit.",
      "tips :": "Pastikan hanya telunjuk yang berdiri tegak.",
      "penggunaan :": "Huruf D digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf E",
      "image": "assets/images/e.png",
      "Cara Membentuk Isyarat :": "Tekuk semua jari ke arah dalam telapak tangan dengan ujung kuku menyentuh sisi ibu jari yang juga ditekuk ke dalam.",
      "Posisi Tangan :": "Telapak menghadap ke depan.",
      "tips :": "Bentuknya mirip cakar yang menguncup rapat.",
      "penggunaan :": "Huruf E digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf F",
      "image": "assets/images/f.png",
      "Cara Membentuk Isyarat :": "Pertemukan ujung jari telunjuk dan ibu jari hingga membentuk lingkaran (seperti tanda OK). Tiga jari lainnya (tengah manis kelingking) dibuka tegak lurus ke atas.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Pastikan jari tengah manis dan kelingking benar-benar lurus agar terlihat tegas.",
      "penggunaan :": "Huruf F digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf G",
      "image": "assets/images/g.png",
      "Cara Membentuk Isyarat :": "Posisikan jari telunjuk dan ibu jari sejajar menunjuk ke samping secara horizontal seolah-olah sedang menunjukkan ukuran kecil. Jari lainnya mengepal.",
      "Posisi Tangan :": "Telapak tangan menghadap ke arah tubuh (menyamping).",
      "tips :": "Jarak antara telunjuk dan ibu jari jangan terlalu lebar.",
      "penggunaan :": "Huruf G digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf H",
      "image": "assets/images/h.png",
      "Cara Membentuk Isyarat :": "Mirip dengan huruf G namun gunakan dua jari (telunjuk dan jari tengah) yang menunjuk ke samping secara sejajar.",
      "Posisi Tangan :": "Tangan diposisikan horizontal ke samping.",
      "tips :": "Pastikan jari manis dan kelingking tertutup rapat oleh ibu jari.",
      "penggunaan :": "Huruf H digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf I",
      "image": "assets/images/i.png",
      "Cara Membentuk Isyarat :": "Kepalkan tangan dan angkat jari kelingking tegak lurus ke atas.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Pastikan jari kelingking tidak melengkung.",
      "penggunaan :": "Huruf I digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf J",
      "image": "assets/images/j.png",
      "Cara Membentuk Isyarat :": "Bentuk huruf I lalu gerakkan kelingking membentuk pola huruf “J” di udara.",
      "Posisi Tangan :": "Gerakan dilakukan menghadap ke depan.",
      "tips :": "Gerakkan perlahan agar bentuk J terlihat jelas.",
      "penggunaan :": "Huruf J digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf K",
      "image": "assets/images/k.png",
      "Cara Membentuk Isyarat :": "Angkat telunjuk dan jari tengah membentuk huruf V, lalu letakkan ibu jari di antara keduanya.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Pastikan sudut V tidak terlalu lebar.",
      "penggunaan :": "Huruf K digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf L",
      "image": "assets/images/l.png",
      "Cara Membentuk Isyarat :": "Bentuk huruf L menggunakan ibu jari dan telunjuk.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Jaga sudut siku antara ibu jari dan telunjuk tetap jelas.",
      "penggunaan :": "Huruf L digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf M",
      "image": "assets/images/m.png",
      "Cara Membentuk Isyarat :": "Letakkan ibu jari di bawah tiga jari pertama.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Pastikan tiga jari terlihat menutupi ibu jari.",
      "penggunaan :": "Huruf M digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf N",
      "image": "assets/images/n.png",
      "Cara Membentuk Isyarat :": "Letakkan ibu jari di bawah dua jari pertama.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Jangan sampai terlihat seperti huruf M.",
      "penggunaan :": "Huruf N digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf O",
      "image": "assets/images/o.png",
      "Cara Membentuk Isyarat :": "Bentuk lingkaran penuh menggunakan semua jari dan ibu jari.",
      "Posisi Tangan :": "Telapak tangan sedikit menyamping.",
      "tips :": "Pastikan bentuk lingkaran terlihat sempurna.",
      "penggunaan :": "Huruf O digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf P",
      "image": "assets/images/p.png",
      "Cara Membentuk Isyarat :": "Bentuk seperti huruf K tetapi diarahkan ke bawah.",
      "Posisi Tangan :": "Tangan menghadap ke bawah sedikit miring.",
      "tips :": "Pastikan arah tangan jelas berbeda dari K.",
      "penggunaan :": "Huruf P digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf Q",
      "image": "assets/images/q.png",
      "Cara Membentuk Isyarat :": "Bentuk seperti huruf G tetapi diarahkan ke bawah.",
      "Posisi Tangan :": "Tangan menghadap ke bawah.",
      "tips :": "Jangan terlalu menekuk telunjuk dan ibu jari.",
      "penggunaan :": "Huruf Q digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf R",
      "image": "assets/images/r.png",
      "Cara Membentuk Isyarat :": "Silangkan jari telunjuk dan jari tengah.",
      "Posisi Tangan :": "Tangan menghadap ke depan.",
      "tips :": "Persilangan jari harus terlihat jelas.",
      "penggunaan :": "Huruf R digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf S",
      "image": "assets/images/s.png",
      "Cara Membentuk Isyarat :": "Kepalkan tangan dengan ibu jari berada di depan jari lainnya.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Jangan letakkan ibu jari di samping karena bisa terlihat seperti A.",
      "penggunaan :": "Huruf S digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf T",
      "image": "assets/images/t.png",
      "Cara Membentuk Isyarat :": "Letakkan ibu jari di antara telunjuk dan jari tengah.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Pastikan ibu jari terlihat sedikit keluar.",
      "penggunaan :": "Huruf T digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf U",
      "image": "assets/images/u.png",
      "Cara Membentuk Isyarat :": "Angkat telunjuk dan jari tengah secara rapat dan lurus.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Jaga kedua jari tetap rapat.",
      "penggunaan :": "Huruf U digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf V",
      "image": "assets/images/v.png",
      "Cara Membentuk Isyarat :": "Angkat telunjuk dan jari tengah membentuk huruf V.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Sudut V harus jelas terlihat.",
      "penggunaan :": "Huruf V digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf W",
      "image": "assets/images/w.png",
      "Cara Membentuk Isyarat :": "Angkat tiga jari pertama membentuk huruf W.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Pastikan jarak antar jari proporsional.",
      "penggunaan :": "Huruf W digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf X",
      "image": "assets/images/x.png",
      "Cara Membentuk Isyarat :": "Tekuk telunjuk membentuk kait sementara jari lain mengepal.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Bentuk kait harus jelas terlihat.",
      "penggunaan :": "Huruf X digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf Y",
      "image": "assets/images/y.png",
      "Cara Membentuk Isyarat :": "Angkat ibu jari dan kelingking, jari lainnya ditekuk.",
      "Posisi Tangan :": "Telapak tangan menghadap ke depan.",
      "tips :": "Pastikan dua jari terbuka penuh.",
      "penggunaan :": "Huruf Y digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
    {
      "title": "Huruf Z",
      "image": "assets/images/z.png",
      "Cara Membentuk Isyarat :": "Gunakan telunjuk untuk menggambar pola huruf Z di udara.",
      "Posisi Tangan :": "Gerakan menghadap ke depan.",
      "tips :": "Gerakan harus membentuk zig-zag yang jelas.",
      "penggunaan :": "Huruf Z digunakan saat mengeja nama atau kata dalam Bahasa Isyarat Indonesia."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF087EDA),
      body: SafeArea(
        child: Column(
          children: [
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
                      'Alfabet Isyarat',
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
                          itemCount: alphabet.length,
                          onPageChanged: (index) {
                            setState(() {
                              currentIndex = index;
                            });
                            _saveAlphabetProgress(index);
                          },
                          itemBuilder: (context, index) {
                            return _buildAlphabetPage(
                              alphabet[index],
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

  Widget _buildAlphabetPage(Map<String, String> item, int index) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = constraints.maxHeight;
        final imageSize =
            (availableHeight * 0.39).clamp(175.0, 260.0).toDouble();

        return Column(
          children: [
            const SizedBox(height: 12),
            const Text(
              'Alfabet Isyarat SIBI',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color.fromARGB(255, 0, 0, 0),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Pelajari huruf A-Z langkah demi langkah \nGeser kartu atau ketuk tombol di bawah.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 20),

            // Gambar alfabet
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
                      '${String.fromCharCode(65 + index)} - ${index + 1} / 26',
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

            // Kartu penjelasan dan label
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

                  // Label biru berada di depan kartu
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

  // Ukuran font penjelasan diatur di sini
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
                  '${String.fromCharCode(65 + currentIndex)} - ${currentIndex + 1} / 26',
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
                  onPressed: currentIndex < alphabet.length - 1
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
              alphabet.length,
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
