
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
      "desc":
          "Terjemahkan bahasa isyarat \nmenjadi teks, atau suara \nmenjadi isyarat."
    },
    {
      "title": "Hearo Voice",
      "image": "assets/images/voice.png",
      "desc":
          "Lihat percakapan sebagai teks \ndan pilih balasan untuk \ndisu arakan."
    },
    {
      "title": "Hearo Learn",
      "image": "assets/images/learn.png",
      "desc":
          "Pelajari alfabet dan angka, lalu \nuji pemahaman melalui latihan \nbertingkat."
    },
    {
      "title": "NOPlay",
      "image": "assets/images/play.png",
      "desc":
          "Latih gerakan dengan Miror \nPractice dan Memory Practice."
    },
  ];

  // MEMBUKA HALAMAN BERDASARKAN KARTU
  void _openMenu(BuildContext context, String title) {
    if (title == "Hearo Sign") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SignScreen()),
      );
    } else if (title == "Hearo Voice") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const VoiceScreen()),
      );
    } else if (title == "Hearo Learn") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LearnScreen()),
      );
    } else if (title == "NOPlay") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const NoPlayScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF007EDA),
      drawer: const HomeDrawer(),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;

            // HEADER RESPONSIF
            final headerHeight =
                (screenHeight * 0.14).clamp(65.0, 105.0);

            // FOOTER RESPONSIF
            final footerHeight =
                (screenHeight * 0.115).clamp(68.0, 92.0);

            // AREA TENGAH
            final contentHeight =
                screenHeight - headerHeight - footerHeight;

            // AREA CAROUSEL DAN TAGLINE
            final carouselHeight = contentHeight * 0.72;
            final taglineHeight = contentHeight * 0.28;

            // UKURAN CARD RESPONSIF
            final cardWidth =
                (screenWidth * 0.82).clamp(190.0, 340.0);

            final cardHeight = carouselHeight * 0.94;

            return Column(
              children: [
                // HEADER
                SizedBox(
                  height: headerHeight,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.07,
                      vertical: headerHeight * 0.13,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.asset(
                          "assets/images/logo.png",
                          width: (screenWidth * 0.39)
                              .clamp(100.0, 150.0),
                          fit: BoxFit.contain,
                        ),
                        Builder(
                          builder: (context) {
                            return GestureDetector(
                              onTap: () {
                                Scaffold.of(context).openDrawer();
                              },
                              child: Padding(
                                padding: EdgeInsets.only(
                                  top: headerHeight * 0.13,
                                ),
                                child: Icon(
                                  Icons.menu,
                                  color: Colors.white,
                                  size: (screenWidth * 0.075)
                                      .clamp(24.0, 30.0),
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
                      // CAROUSEL
                      SizedBox(
                        height: carouselHeight,
                        child: CarouselSlider.builder(
                          carouselController: carouselController,
                          itemCount: menus.length,
                          itemBuilder: (context, index, realIndex) {
                            final item = menus[index];

                            return _buildCard(
                              context,
                              item,
                              currentIndex == index,
                              cardWidth,
                              cardHeight,
                              screenWidth,
                            );
                          },
                          options: CarouselOptions(
                            height: carouselHeight,
                            viewportFraction: 0.85,
                            enlargeCenterPage: true,
                            enlargeFactor: 0.15,
                            enableInfiniteScroll: true,
                            onPageChanged: (index, reason) {
                              setState(() {
                                currentIndex = index;
                              });
                            },
                          ),
                        ),
                      ),

                      // AREA TAGLINE
                      SizedBox(
                        height: taglineHeight,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // INDIKATOR CAROUSEL
                            Row(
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

                            SizedBox(height: taglineHeight * 0.12),

                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.04,
                              ),
                              child: Column(
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      "Ketuk kartu untuk membuka • Geser untuk fitur lain",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: (screenWidth * 0.031)
                                            .clamp(9.0, 12.0),
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      "Beyond Words, Beyond Barriers.",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: (screenWidth * 0.034)
                                            .clamp(10.0, 13.0),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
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
                  height: footerHeight,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(35),
                    ),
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
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.22),
                        blurRadius: 8,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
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
                            _nav(
                              "assets/images/keyboard.png",
                              "Keyboard",
                              footerHeight,
                              screenWidth,
                            ),
                            _nav(
                              "assets/images/chat_ai.png",
                              "Chat AI",
                              footerHeight,
                              screenWidth,
                            ),
                            _nav(
                              "assets/images/add_gesture.png",
                              "Add Gesture",
                              footerHeight,
                              screenWidth,
                            ),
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
            );
          },
        ),
      ),
    );
  }

  // CARD MENU
  Widget _buildCard(
    BuildContext context,
    Map<String, String> item,
    bool active,
    double cardWidth,
    double cardHeight,
    double screenWidth,
  ) {
    // POSISI DAN UKURAN CARD PUTIH
    final actualCardTop = cardHeight * 0.24;
    final actualCardHeight = cardHeight * 0.72;

    // UKURAN GAMBAR MENGIKUTI CARD
    final imageWidth =
        (cardWidth * 0.58).clamp(110.0, 190.0);

    // UKURAN TOMBOL
    final buttonWidth =
        (cardWidth * 0.40).clamp(90.0, 115.0);

    final buttonHeight =
        (cardHeight * 0.09).clamp(32.0, 42.0);

    return SizedBox(
      width: cardWidth,
      height: cardHeight,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // KARTU PUTIH
          Positioned(
            top: actualCardTop,
            left: 0,
            right: 0,
            height: actualCardHeight,
            child: Container(
              width: cardWidth,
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
                padding: EdgeInsets.fromLTRB(
                  cardWidth * 0.075,
                  actualCardHeight * 0.30,
                  cardWidth * 0.075,
                  actualCardHeight * 0.10,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item["title"]!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: (cardWidth * 0.10)
                              .clamp(21.0, 30.0),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    SizedBox(height: actualCardHeight * 0.045),

                    Expanded(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.topLeft,
                          child: Text(
                            item["desc"]!,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              color: const Color.fromARGB(186, 0, 0, 0),
                              fontSize: (cardWidth * 0.047)
                                  .clamp(11.0, 14.0),
                              height: 1.5,
                            ),
                          ),
                        ),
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
            curve: Curves.easeInOut,
            top: active
              ? cardHeight * 0.06
              : cardHeight * 0.014,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 300),
              scale: active ? 1.08 : 0.92,
              child: Image.asset(
                item["image"]!,
                width: imageWidth,
                fit: BoxFit.contain,
              ),
            ),
          ),

          // TOMBOL BUKA
          Positioned(
            top: actualCardTop +
                actualCardHeight -
                buttonHeight * 0.5,
            child: GestureDetector(
              onTap: () {
                _openMenu(context, item["title"]!);
              },
              child: Container(
                width: buttonWidth,
                height: buttonHeight,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF087EDA),
                      Color(0xFF005FAF),
                    ],
                  ),
                  border: Border.all(
                    color: const Color(0xFF005B9E),
                    width: 0.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.22),
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.play_circle_filled,
                      color: Colors.white,
                      size: (buttonHeight * 0.62).clamp(19.0, 25.0),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "Buka",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize:
                            (buttonHeight * 0.35).clamp(11.0, 14.0),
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
  Widget _nav(
    String image,
    String title,
    double footerHeight,
    double screenWidth,
  ) {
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
        width: screenWidth / 3,
        height: footerHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              image,
              width: (footerHeight * 0.56).clamp(32.0, 52.0),
              height: (footerHeight * 0.56).clamp(32.0, 52.0),
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: (screenWidth * 0.034).clamp(10.0, 13.0),
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
