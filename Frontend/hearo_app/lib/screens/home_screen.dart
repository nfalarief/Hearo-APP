
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';

import 'sign_screen.dart';
import 'voice_screen.dart';
import 'learn_screen.dart';
import 'noplay_screen.dart';
import 'keyboard_screen.dart';
import 'chat_ai_screen.dart';
import 'add_gesture_screen.dart';
import 'home_drawer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;

  final CarouselSliderController carouselController =
      CarouselSliderController();

  final List<Map<String, String>> menus = [
    {
      "title": "Hearo Sign",
      "image": "assets/images/sign.png",
      "desc": "Terjemahkan bahasa isyarat \nmenjadi teks, atau suara \nmenjadi isyarat."
    },
    {
      "title": "Hearo Voice",
      "image": "assets/images/voice.png",
      "desc": "Lihat percakapan sebagai teks \ndan pilih balasan untuk \ndisu arakan."
    },
    {
      "title": "Hearo Learn",
      "image": "assets/images/learn.png",
      "desc": "Pelajari alfabet dan angka, lalu \nuji pemahaman melalui latihan \nbertingkat."
    },
    {
      "title": "NOPlay",
      "image": "assets/images/play.png",
      "desc": "Latih gerakan dengan Miror \nPractice dan Memory Practice."
    },
  ];

  // MEMBUKA HALAMAN BERDASARKAN KARTU
  void _openMenu(BuildContext context, String title) {
    if (title == "Hearo Sign") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const SignScreen(),
        ),
      );
    } else if (title == "Hearo Voice") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const VoiceScreen(),
        ),
      );
    } else if (title == "Hearo Learn") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const LearnScreen(),
        ),
      );
    } else if (title == "NOPlay") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const NoPlayScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF007EDA),
      drawer: const HomeDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            SizedBox(
              height: 115,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 15,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset(
                      "assets/images/logo.png",
                      width: 150,
                      fit: BoxFit.contain,
                    ),

                    Builder(
                      builder: (context) {
                        return GestureDetector(
                          onTap: () {
                            Scaffold.of(context).openDrawer();
                          },
                          child: const Padding(
                            padding: EdgeInsets.only(top: 15),
                            child: Icon(
                              Icons.menu,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // CAROUSEL DAN TAGLINE
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: CarouselSlider.builder(
                      carouselController: carouselController,
                      itemCount: menus.length,
                      itemBuilder: (context, index, realIndex) {
                        final item = menus[index];

                        return _buildCard(
                          context,
                          item,
                          currentIndex == index,
                        );
                      },
                      options: CarouselOptions(
                        height: 500,
                        viewportFraction: 0.85,
                        enlargeCenterPage: true,
                        enableInfiniteScroll: true,
                        onPageChanged: (index, reason) {
                          setState(() {
                            currentIndex = index;
                          });
                        },
                      ),
                    ),
                  ),

                  // INDIKATOR CAROUSEL
                  Transform.translate(
                    offset: const Offset(0, -10),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          menus.length,
                          (index) {
                            final isActive = currentIndex == index;

                            return GestureDetector(
                              onTap: () {
                                carouselController.animateToPage(index);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(
                                  milliseconds: 250,
                                ),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? const Color(0xFFFFC72C)
                                      : Colors.white.withOpacity(0.7),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  // TAGLINE DAN TULISAN TAMBAHAN
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 35,
                      bottom: 15,
                    ),
                    child: Column(
                      children: [
                        // TULISAN TAMBAHAN
                        Transform.translate(
                          offset: const Offset(0, -25),
                          child: const Text(
                            "Ketuk kartu untuk membuka • Geser untuk fitur lain",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ),

                        const SizedBox(height: 7),

                        // TAGLINE UTAMA
                        const Text(
                          "Beyond Words, Beyond Barriers.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // BOTTOM NAVIGATION BAR
            Container(
              height: 95,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(35),
                ),

                // GRADASI GLOSSY
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0785D8),
                    Color(0xFF007EDA),
                    Color(0xFF0075C9),
                  ],
                  stops: [0.0, 0.3, 1.0],
                ),

                // BAYANGAN LUAR LEMBUT
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.22),
                    blurRadius: 8,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),

              // FOOTER DENGAN INNER SHADOW
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(35),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // MENU FOOTER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _nav(Icons.keyboard_alt, "Keyboard"),
                        _nav(Icons.smart_toy, "Chat AI"),
                        _nav(Icons.bookmark_add, "Add Gesture"),
                      ],
                    ),

                    // INNER SHADOW BAGIAN ATAS
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 16,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.20),
                                Colors.black.withOpacity(0.08),
                                Colors.transparent,
                              ],
                              stops: [0.0, 0.4, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // HIGHLIGHT KACA BAGIAN ATAS
                    Positioned(
                      top: 1,
                      left: 25,
                      right: 25,
                      height: 2,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // CARD
  Widget _buildCard(
    BuildContext context,
    Map<String, String> item,
    bool active,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(
        top: 20,
        bottom: 35,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // KARTU PUTIH
          Positioned(
            top: 50,
            child: Container(
              width: 300,
              height: 330,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.15),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  22,
                  115,
                  22,
                  30,
                ),
                child: Column(
                  children: [
                    Text(
                      item["title"]!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 18),

                    Text(
                      item["desc"]!,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // GAMBAR MENU
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            top: active ? -15 : 25,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 300),
              scale: active ? 1.08 : 0.92,
              child: Image.asset(
                item["image"]!,
                width: 180,
              ),
            ),
          ),

          // TOMBOL BUKA
          Positioned(
            top: 50 + 330 - 20,
            child: GestureDetector(
              onTap: () {
                _openMenu(context, item["title"]!);
              },
              child: Container(
                width: 100,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),

                  // WARNA TOMBOL BIRU
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF087EDA),
                      Color(0xFF005FAF),
                    ],
                  ),

                  // BORDER HALUS
                  border: Border.all(
                    color: const Color(0xFF005B9E),
                    width: 0.8,
                  ),

                  // BAYANGAN TOMBOL
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.22),
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.play_circle_filled,
                      color: Colors.white,
                      size: 25,
                    ),

                    SizedBox(width: 4),

                    Text(
                      "Buka",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // BOTTOM NAVIGATION
  Widget _nav(IconData icon, String title) {
    return InkWell(
      onTap: () {
        if (title == "Keyboard") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const KeyboardScreen(),
            ),
          );
        } else if (title == "Chat AI") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ChatAiScreen(),
            ),
          );
        } else if (title == "Add Gesture") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddGestureScreen(),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        width: 90,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 55,
            ),

            const SizedBox(height: 2),

            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
