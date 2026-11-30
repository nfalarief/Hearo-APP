
import 'package:flutter/material.dart';

class SyaratScreen extends StatefulWidget {
  const SyaratScreen({super.key});

  @override
  State<SyaratScreen> createState() => _SyaratScreenState();
}

class _SyaratScreenState extends State<SyaratScreen> {
  final GlobalKey _pendahuluanKey = GlobalKey();
  final GlobalKey _kewajibanKey = GlobalKey();
  final GlobalKey _layananKey = GlobalKey();
  final GlobalKey _tanggungJawabKey = GlobalKey();
  final GlobalKey _perubahanKey = GlobalKey();

  final Color backgroundColor = const Color(0xFF007BFF);
  final Color cardColor = const Color(0xFFF7F4E9);
  final Color titleColor = const Color(0xFF18324D);

  // NAVIGASI DAFTAR ISI
  void _scrollToSection(GlobalKey key) {
    final targetContext = key.currentContext;

    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        alignment: 0.05,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(30),
                    child: const Padding(
                      padding: EdgeInsets.all(5),
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),

                  const Expanded(
                    child: Text(
                      "Terms and Conditions",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(width: 38),
                ],
              ),
            ),

            // BODY
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 25),
                child: Column(
                  children: [
                    // KARTU GAMBAR DAN JUDUL
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(13),
                            ),
                            child: Image.asset(
                              'assets/images/syarat.png',
                              width: double.infinity,
                              height: 155,
                              fit: BoxFit.cover,
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              15,
                              10,
                              15,
                              13,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Syarat & Ketentuan",
                                  style: const TextStyle(
                                    color: Color(0xFF48A111),
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 3),

                                const Text(
                                  "Terakhir diperbarui: 24 Mei 2024",
                                  style: TextStyle(
                                    color: Color.fromARGB(255, 0, 0, 0),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    // KARTU DAFTAR ISI
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Daftar Isi",
                            style: TextStyle(
                              color: Color.fromARGB(255, 0, 0, 0),
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          _buildContentsItem(
                            "1. Pendahuluan",
                            () => _scrollToSection(_pendahuluanKey),
                          ),

                          _buildContentsItem(
                            "2. Kewajiban Pengguna",
                            () => _scrollToSection(_kewajibanKey),
                          ),

                          _buildContentsItem(
                            "3. Penggunaan Layanan",
                            () => _scrollToSection(_layananKey),
                          ),

                          _buildContentsItem(
                            "4. Batasan Tanggung Jawab",
                            () => _scrollToSection(_tanggungJawabKey),
                          ),

                          _buildContentsItem(
                            "5. Perubahan Ketentuan",
                            () => _scrollToSection(_perubahanKey),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    // 1. PENDAHULUAN
                    _buildSectionCard(
                      sectionKey: _pendahuluanKey,
                      icon: Icons.info_outline,
                      iconColor: const Color(0xFF48A111),
                      title: "1. Pendahuluan",
                      content: const Text(
                        "Selamat datang di Hearo, aplikasi yang dirancang untuk menjembatani komunikasi antara teman Tuli dan teman Dengar. Hearo menghadirkan teknologi AI untuk membantu komunikasi melalui bahasa isyarat, teks, dan suara. Dengan menggunakan aplikasi ini, Anda menyetujui panduan dan ketentuan penggunaan yang telah ditetapkan.",
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontSize: 13,
                          height: 1.6,
                        ),
                        textAlign: TextAlign.left,
                      ),
                    ),

                    const SizedBox(height: 13),

                    // 2. KEWAJIBAN PENGGUNA
                    _buildSectionCard(
                      sectionKey: _kewajibanKey,
                      icon: Icons.verified_user_outlined,
                      iconColor: const Color(0xFF48A111),
                      title: "2. Kewajiban Pengguna",
                      content: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildBullet(
                            "Memberikan informasi yang sesuai dan akurat saat menggunakan aplikasi.",
                          ),
                          _buildBullet(
                            "Menggunakan fitur Hearo dengan bijak dan bertanggung jawab.",
                          ),
                          _buildBullet(
                            "Menghormati privasi serta hak pengguna lain.",
                          ),
                          _buildBullet(
                            "Memastikan izin kamera dan mikrofon diberikan saat menggunakan fitur yang membutuhkannya.",
                          ),
                          _buildBullet(
                            "Tidak menggunakan aplikasi untuk menyebarkan konten yang mengandung unsur pelecehan, diskriminasi, atau tindakan merugikan lainnya.",
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 13),

                    // 3. PENGGUNAAN LAYANAN
                    _buildSectionCard(
                      sectionKey: _layananKey,
                      icon: Icons.settings_voice_outlined,
                      iconColor: const Color(0xFF48A111),
                      title: "3. Penggunaan Layanan",
                      content: const Text(
                        "Hearo menyediakan berbagai fitur untuk mendukung komunikasi inklusif, seperti komunikasi isyarat melalui kamera, konversi teks dan suara, asisten AI, serta pembelajaran bahasa isyarat. Pengguna diharapkan memanfaatkan fitur tersebut sesuai dengan tujuan aplikasi, yaitu mempermudah interaksi dan meningkatkan aksesibilitas komunikasi.",
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontSize: 13,
                          height: 1.6,
                        ),
                        textAlign: TextAlign.left,
                      ),
                    ),

                    const SizedBox(height: 13),

                    // 4. BATASAN TANGGUNG JAWAB
                    _buildSectionCard(
                      sectionKey: _tanggungJawabKey,
                      icon: Icons.gavel_outlined,
                      iconColor: const Color(0xFFE53935),
                      title: "4. Batasan Tanggung Jawab",
                      content: const Text(
                        "Hearo menggunakan teknologi AI untuk membantu proses penerjemahan dan komunikasi. Hasil pengenalan gerakan, konversi bahasa isyarat, maupun respons AI dapat memiliki keterbatasan dan tidak selalu sepenuhnya akurat. Pengguna disarankan melakukan konfirmasi apabila informasi yang dihasilkan kurang jelas atau berpotensi menimbulkan kesalahpahaman.",
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontSize: 13,
                          height: 1.6,
                        ),
                        textAlign: TextAlign.left,
                      ),
                    ),

                    const SizedBox(height: 13),

                    // 5. PERUBAHAN KETENTUAN
                    _buildSectionCard(
                      sectionKey: _perubahanKey,
                      icon: Icons.update_outlined,
                      iconColor: const Color(0xFF48A111),
                      title: "5. Perubahan Ketentuan",
                      content: const Text(
                        "Hearo berhak memperbarui panduan dan ketentuan penggunaan sewaktu-waktu sesuai dengan pengembangan fitur dan kebutuhan layanan. Setiap perubahan akan diinformasikan melalui aplikasi agar pengguna dapat mengetahui ketentuan terbaru.",
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontSize: 13,
                          height: 1.6,
                        ),
                        textAlign: TextAlign.left,
                      ),
                    ),

                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ITEM DAFTAR ISI
  Widget _buildContentsItem(String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            const Icon(
              Icons.arrow_right,
              color: Color(0xFF48A111),
              size: 20,
            ),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // KARTU ISI KETENTUAN
  Widget _buildSectionCard({
    required GlobalKey sectionKey,
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget content,
  }) {
    return Container(
      key: sectionKey,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: iconColor,
                size: 20,
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          content,
        ],
      ),
    );
  }

  // BULLET KEWAJIBAN PENGGUNA
  Widget _buildBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "• ",
            style: TextStyle(
              color: Color.fromARGB(255, 0, 0, 0),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),

          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color.fromARGB(255, 0, 0, 0),
                fontSize: 13,
                height: 1.5,
              ),
              textAlign: TextAlign.justify,
            ),
          ),
        ],
      ),
    );
  }
}
