
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'advanced_screen.dart';

class AdvancedLevelScreen extends StatefulWidget {
  const AdvancedLevelScreen({super.key});

  @override
  State<AdvancedLevelScreen> createState() => _AdvancedLevelScreenState();
}

class _AdvancedLevelScreenState extends State<AdvancedLevelScreen> {
  static const int totalLevels = 10;

  int unlockedLevel = 1;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLevel = prefs.getInt('unlockedAdvancedLevel') ?? 1;

    if (!mounted) return;

    setState(() {
      unlockedLevel = savedLevel.clamp(1, totalLevels);
      isLoading = false;
    });
  }

  void _openLevel(int level) {
    if (level > unlockedLevel) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selesaikan level sebelumnya terlebih dahulu.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdvancedScreen(level: level),
      ),
    ).then((_) => _loadProgress());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff087EDA),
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
                        'Advanced',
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
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xff102A43),
 borderRadius: BorderRadius.circular(48),
                ),
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      )
                    : Column(
                        children: [
                          const Text(
                            'Pilih Level',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Level terbuka: $unlockedLevel dari $totalLevels',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 25),
                          Expanded(
                            child: GridView.builder(
                              itemCount: totalLevels,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 15,
                                mainAxisSpacing: 20,
                                childAspectRatio: 0.9,
                              ),
                              itemBuilder: (context, index) {
                                final level = index + 1;
                                final isUnlocked = level <= unlockedLevel;

                                return _AdvancedLevelTile(
                                  level: level,
                                  isUnlocked: isUnlocked,
                                  onTap: () => _openLevel(level),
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

class _AdvancedLevelTile extends StatelessWidget {
  final int level;
  final bool isUnlocked;
  final VoidCallback onTap;

  const _AdvancedLevelTile({
    required this.level,
    required this.isUnlocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: isUnlocked
              ? const Color(0xff087EDA)
              : const Color(0xff34465C),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isUnlocked ? Colors.white : Colors.white24,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUnlocked ? Icons.star_rounded : Icons.lock_rounded,
              color: isUnlocked ? Colors.amber : Colors.white54,
              size: 34,
            ),
            const SizedBox(height: 7),
            Text(
              'Level $level',
              style: TextStyle(
                color: isUnlocked ? Colors.white : Colors.white54,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isUnlocked ? 'Terbuka' : 'Terkunci',
              style: TextStyle(
                color: isUnlocked ? Colors.white70 : Colors.white38,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
