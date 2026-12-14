
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const Color primaryBlue = Color(0xFF007EDA);
  static const Color darkBlue = Color(0xFF0067B8);
  static const Color titleColor = Color(0xFF10284B);
  static const Color lightBlue = Color(0xFFF3F8FC);

  final List<Map<String, String>> onboardingData = [
    {
      'title': 'Hearo Sign',
      'description':
          'Terjemahkan isyarat menjadi teks, atau ubah suara dan teks menjadi isyarat.',
      'subtitle':
          'Pilih Sign To Speech atau Speech To Sign.',
      'image': 'assets/images/splash_screen_2.png',
    },
    {
      'title': 'Hearo Voice',
      'description':
          'Ikuti percakapan sebagai teks, lalu pilih balasan untuk disuarakan.',
      'subtitle':
          'Gunakan mikrofon dan frasa balasan cepat.',
      'image': 'assets/images/splash_screen_3.png',
    },
    {
      'title': 'Hearo Learn & NOPlay',
      'description':
          'Hearo Learn: pelajari alfabet, angka, dan kuis. NOPlay: latih isyarat lewat permainan.',
      'image': 'assets/images/splash_screen_4.png',
      'learnTitle': 'Hearo Learn',
      'learnSubtitle': 'Alfabet, angka,\ndan kuis',
      'playTitle': 'NOPlay',
      'playSubtitle': 'Latih ingatan\ndan gerakan',
    },
  ];

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  void _nextPage() {
    if (_currentPage == onboardingData.length - 1) {
      _goToLogin();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              // HEADER: NOMOR HALAMAN DAN SKIP
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  20, 8, 20, 0,
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_currentPage + 1}/${onboardingData.length}',
                      style: const TextStyle(
                        color: primaryBlue,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: _goToLogin,
                      style: TextButton.styleFrom(
                        foregroundColor: primaryBlue,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 5,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          color: primaryBlue,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // HALAMAN ONBOARDING
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (value) {
                    setState(() {
                      _currentPage = value;
                    });
                  },
                  itemCount: onboardingData.length,
                  itemBuilder: (context, index) {
                    return _buildOnboardingPage(
                      index,
                      onboardingData[index],
                    );
                  },
                ),
              ),

              // NAVIGASI BAWAH
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  20, 8, 20, 12,
                ),
                child: Row(
                  children: [
                    // TOMBOL BACK
                    SizedBox(
                      width: 55,
                      child: _currentPage > 0
                          ? TextButton(
                              onPressed: _previousPage,
                              style: TextButton.styleFrom(
                                foregroundColor: primaryBlue,
                                padding: EdgeInsets.zero,
                                minimumSize:
                                    const Size(50, 40),
                                tapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Back',
                                style: TextStyle(
                                  color: primaryBlue,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),

                    // DOT INDICATOR
                    Expanded(
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: List.generate(
                          onboardingData.length,
                          (index) => _buildDot(index),
                        ),
                      ),
                    ),

                    // TOMBOL NEXT / START
                    SizedBox(
                      width: 55,
                      child: TextButton(
                        onPressed: _nextPage,
                        style: TextButton.styleFrom(
                          foregroundColor: primaryBlue,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(50, 40),
                          tapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          _currentPage ==
                                  onboardingData.length - 1
                              ? 'Start'
                              : 'Next',
                          style: const TextStyle(
                            color: primaryBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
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
    );
  }

  // KONTEN SETIAP HALAMAN
  Widget _buildOnboardingPage(
    int index,
    Map<String, String> data,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          // JARAK JUDUL DARI HEADER
          const SizedBox(height: 50),

          // JUDUL EXTRA BOLD
          Text(
            data['title']!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: titleColor,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),

          // ILUSTRASI
          Expanded(
            flex: 6,
            child: Padding(
              padding: EdgeInsets.only(
                top: index == 0 ? 15 : 12,
                bottom: index == 2 ? 8 : 10,
              ),
              child: Transform.translate(
                offset: const Offset(0, -25),
                child: SizedBox(
                  width: double.infinity,
                  child: Image.asset(
                    data['image']!,
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                  ),
                ),
              ),
            ),
          ),

          // DESKRIPSI EXTRA BOLD
          Transform.translate(
            offset: const Offset(0, -30),
            child: Text(
              data['description']!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: titleColor,
                fontSize: 14,
                height: 1.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          if (index == 2) ...[
            // KARTU HEARO LEARN DAN NOPLAY
            const SizedBox(height: 20),
            _buildFeatureCards(data),
            const SizedBox(height: 18),
          ] else ...[
            // KETERANGAN HALAMAN 1 DAN 2
            Expanded(
              flex: 2,
              child: Center(
                child: Text(
                  data['subtitle']!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: titleColor,
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // KARTU FITUR HEARO LEARN DAN NOPLAY
  Widget _buildFeatureCards(Map<String, String> data) {
    return Row(
      children: [
        // HEARO LEARN
        Expanded(
          child: _buildFeatureCard(
            image: 'assets/images/learn.png',
            title: data['learnTitle']!,
            subtitle: data['learnSubtitle']!,
          ),
        ),

        const SizedBox(width: 12),

        // NOPLAY
        Expanded(
          child: _buildFeatureCard(
            image: 'assets/images/play.png',
            title: data['playTitle']!,
            subtitle: data['playSubtitle']!,
          ),
        ),
      ],
    );
  }

  // KOMPONEN KARTU FITUR
  Widget _buildFeatureCard({
    required String image,
    required String title,
    required String subtitle,
  }) {
    return Container(
      height: 96,
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          // GAMBAR DARI ASSETS DASHBOARD
          Image.asset(
            image,
            width: 54,
            height: 58,
            fit: BoxFit.contain,
          ),

          const SizedBox(width: 7),

          // TEKS FITUR
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: titleColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: titleColor,
                    fontSize: 12.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // DOT INDICATOR
  Widget _buildDot(int index) {
    final isActive = _currentPage == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive ? 18 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: isActive
            ? primaryBlue
            : Colors.white,
        border: Border.all(
          color: isActive
              ? primaryBlue
              : const Color(0xFF38516D),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
