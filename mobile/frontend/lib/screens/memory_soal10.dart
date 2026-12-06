import 'package:flutter/material.dart';
import 'memory_peragaan10.dart';
import 'memory_practice_screen.dart';

class MemorySoal10 extends StatelessWidget {
  const MemorySoal10({super.key});

@override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF087BCB),

      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MemoryPracticeScreen(),
                        ),
                        (route) => false,
                      );
                    },
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      "Memory Practice",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 32),
                ],
              ),
            ),

            // KONTEN UTAMA
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 5, 20, 20),
                child: Column(
                  children: [
                    // KARTU PENJELASAN
                    Container(
                      width: double.infinity,
                      height: 300,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 28,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F8FF),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 5,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // GAMBAR MEMORY
                          Image.asset(
                            "assets/images/memory.png",
                            width: 100,
                            height: 100,
                            fit: BoxFit.contain,
                          ),

                          const SizedBox(height: 12),

                          const Text(
                            "Ingat dan Peragakan",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF101B70),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          const Text(
                            "Ingat gerakan isyarat untuk kata/kalimat berikut, "
                            "\nlalu peragakan dengan benar.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color.fromARGB(255, 0, 0, 0),
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // KARTU SOAL
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(
                        25,
                        28,
                        25,
                        30,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F8FF),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 5,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // NOMOR SOAL
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 216, 222, 247),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              "Kata 10 dari 10",
                              style: TextStyle(
                                color: Color(0xFF101B70),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          const SizedBox(height: 25),

                          // KATA YANG DIINGAT
                          const Text(
                            "Sama-sama",
                            style: TextStyle(
                              color: Color(0xFF101B70),
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 22),

                          // KOTAK PENGINGAT
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 255, 245, 229),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFFFD329),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.lightbulb_outline,
                                      color: Colors.white,
                                      size: 23,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Ingat!",
                                        style: TextStyle(
                                          color: Color(0xFF5C4210),
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 3),
                                      Text(
                                        "Tidak ada bantuan visual pada "
                                        "mode ini. Andalkan ingatanmu!",
                                        style: TextStyle(
                                          color: Color(0xFF5C4210),
                                          fontSize: 12,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 25),

                          // TOMBOL AUDIO
                          TextButton.icon(
                            onPressed: () {
                              // Tambahkan fungsi pemutar audio di sini.
                            },
                            icon: const Icon(
                              Icons.volume_up,
                              color: Color.fromARGB(255, 40, 55, 168),
                              size: 19,
                            ),
                            label: const Text(
                              "Putar audio kata",
                              style: TextStyle(
                                color: Color.fromARGB(255, 40, 55, 168),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // TOMBOL MULAI PERAGAAN
      bottomNavigationBar: Container(
        color: const Color(0xFF102A43),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                  MaterialPageRoute(
                  builder: (_) => const MemoryPeragaan10(),
                ),
              );           
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF087BCB),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Text(
              "Mulai peragaan",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
