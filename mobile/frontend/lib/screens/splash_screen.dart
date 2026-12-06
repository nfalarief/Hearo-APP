
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'onboarding_screen.dart';
import 'home_screen.dart';
import '../services/api_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6500),
    );

    _controller.addStatusListener((status) async {
      if (status == AnimationStatus.completed && mounted) {
        // Cek apakah sudah login
        final loggedIn = await ApiService.isLoggedIn();
        if (!mounted) return;
        if (loggedIn) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const OnboardingScreen()),
          );
        }
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;

          // Ukuran lingkaran 
          final circleSize = math.sqrt(
            width * width + height * height,
          ) * 2.0;

          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final progress = _controller.value;

              // 1. BOLA JATUH
              final dropProgress =
                  (progress / 0.22).clamp(0.0, 1.0);

              final dropCurve =
                  Curves.bounceOut.transform(dropProgress);

              final startOffset = -(height / 2 + 25);

              final dropOffset =
                  startOffset * (1 - dropCurve);

              // 2. BOLA MEMBESAR
              final expandProgress =
                  ((progress - 0.20) / 0.40).clamp(0.0, 1.0);

              final expandCurve =
                  Curves.easeInOutCubic.transform(expandProgress);

              final ballSize =
                  40 + ((circleSize - 40) * expandCurve);

              // 3. LOGO MUNCUL
              final logoProgress =
                  ((progress - 0.40) / 0.18).clamp(0.0, 1.0);

              final logoOpacity =
                  Curves.easeInOut.transform(logoProgress);

              final logoScale =
                  0.8 + (0.8 * logoProgress);

              return Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // BACKGROUND PUTIH
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Colors.white,
                    ),
                  ),

                  // BOLA GRADASI
                  Center(
                    child: OverflowBox(
                      minWidth: 0,
                      minHeight: 0,
                      maxWidth: circleSize,
                      maxHeight: circleSize,
                      child: Transform.translate(
                        offset: Offset(0, dropOffset),
                        child: SizedBox(
                          width: ballSize,
                          height: ballSize,
                          child: const DecoratedBox(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF007EDA),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // LOGO HEARO
                  Center(
                    child: Opacity(
                      opacity: logoOpacity,
                      child: Transform.scale(
                        scale: logoScale,
                        child: Image.asset(
                          "assets/images/logo.png",
                          width: 220,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
