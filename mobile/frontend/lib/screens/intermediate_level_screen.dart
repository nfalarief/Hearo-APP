import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'intermediate_screen.dart';

class IntermediateLevelScreen extends StatefulWidget {
  const IntermediateLevelScreen({super.key});

  @override
  State<IntermediateLevelScreen> createState() =>
      _IntermediateLevelScreenState();
}

class _IntermediateLevelScreenState
    extends State<IntermediateLevelScreen> {
  static const Color backgroundColor = Color(0xFF087EDA);
  static const Color panelColor = Color(0xFF102A43);
  static const int totalLevels = 10;

  int unlockedLevel = 1;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  // MEMBACA PROGRES LEVEL
  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLevel =
        prefs.getInt('unlockedIntermediateLevel') ?? 1;

    if (!mounted) return;

    setState(() {
      unlockedLevel = savedLevel.clamp(1, totalLevels);
      isLoading = false;
    });
  }

  // MEMBUKA LEVEL
  void _openLevel(BuildContext context, int level) {
    if (level > unlockedLevel) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selesaikan level sebelumnya untuk membuka level ini.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => IntermediateScreen(level: level),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 20,
              ),
              child: SizedBox(
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                    const Center(
                      child: Text(
                        'Intermediate',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // PANEL LEVEL
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: panelColor,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(35),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 28),

                    const Text(
                      'Pilih Level',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Selesaikan setiap level untuk melanjutkan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color:Colors.white,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // GRID RESPONSIF
                    Expanded(
                      child: isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final screenWidth =
                                    constraints.maxWidth;

                                final horizontalPadding =
                                    screenWidth * 0.065;

                                final spacing =
                                    (screenWidth * 0.045)
                                        .clamp(10.0, 18.0);

                                final availableWidth =
                                    screenWidth -
                                    (horizontalPadding * 2) -
                                    (spacing * 2);

                                final tileSize =
                                    (availableWidth / 3)
                                        .clamp(75.0, 125.0);

                                return GridView.builder(
                                  padding: EdgeInsets.fromLTRB(
                                    horizontalPadding,
                                    5,
                                    horizontalPadding,
                                    30,
                                  ),
                                  itemCount: totalLevels,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: spacing,
                                    mainAxisSpacing: spacing,
                                    mainAxisExtent: tileSize,
                                  ),
                                  itemBuilder: (context, index) {
                                    final level = index + 1;
                                    final isUnlocked =
                                        level <= unlockedLevel;

                                    return _LevelTile(
                                      level: level,
                                      isUnlocked: isUnlocked,
                                      onTap: () =>
                                          _openLevel(context, level),
                                    );
                                  },
                                );
                              },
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
      }

// WIDGET KOTAK LEVEL
class _LevelTile extends StatelessWidget {
  final int level;
  final bool isUnlocked;
  final VoidCallback onTap;

  const _LevelTile({
    required this.level,
    required this.isUnlocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            color: isUnlocked
                ? Colors.white
                : const Color(0xFFCBD5E1),
            borderRadius: BorderRadius.circular(20),
            border: isUnlocked
                ? Border.all(
                    color: const Color(0xFF48B4FF),
                    width: 3,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 7,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isUnlocked
                    ? Icons.star_rounded
                    : Icons.lock_rounded,
                color: isUnlocked
                    ? const Color(0xFFFFB800)
                    : const Color(0xFF64748B),
                size: 30,
              ),

              const SizedBox(height: 5),

              Text(
                'Level $level',
                style: TextStyle(
                  color: isUnlocked
                      ? const Color(0xFF102A43)
                      : const Color(0xFF64748B),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                isUnlocked ? 'Mulai' : 'Terkunci',
                style: TextStyle(
                  color: isUnlocked
                      ? const Color(0xFF087EDA)
                      : const Color(0xFF64748B),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
