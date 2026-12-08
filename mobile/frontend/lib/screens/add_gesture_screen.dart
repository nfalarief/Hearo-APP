
import 'package:flutter/material.dart';

import 'gesture1_screen.dart';
import 'gesture2_screen.dart';
import 'gesture3_screen.dart';
import 'gesture4_screen.dart';
import 'gesture_record_screen.dart';
import 'gesture_detail_screen.dart';

class AddGestureScreen extends StatefulWidget {
  const AddGestureScreen({super.key});

  // Koleksi gerakan buatan pengguna.
  // Data ini bertahan selama aplikasi berjalan.
  static final List<Map<String, String>> customGestures = [];

  // Tambahkan gerakan baru atau perbarui nama jika videoPath sudah ada.
  static void addCustomGesture({
    required String gestureName,
    required String videoPath,
  }) {
    final existingIndex = customGestures.indexWhere(
      (gesture) => gesture['videoPath'] == videoPath,
    );

    final newGesture = {
      'gestureName': gestureName,
      'videoPath': videoPath,
    };

    if (existingIndex != -1) {
      customGestures[existingIndex] = newGesture;
    } else {
      customGestures.add(newGesture);
    }
  }

  @override
  State<AddGestureScreen> createState() => _AddGestureScreenState();
}

class _AddGestureScreenState extends State<AddGestureScreen> {
  final List<String> gestureList = [
    'Kicau Mania',
    'Atas Bawah Cantik',
    'Kamu Kepo Sekali',
    'Putar Badan Dikit',
  ];

  void _openGesturePage(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const Gesture1Screen(),
          ),
        );
        break;

      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const Gesture2Screen(),
          ),
        );
        break;

      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const Gesture3Screen(),
          ),
        );
        break;

      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const Gesture4Screen(),
          ),
        );
        break;
    }
  }

  void _openCustomGesture(int index) {
    final gesture = AddGestureScreen.customGestures[index];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GestureDetailScreen(
          gestureName: gesture['gestureName']!,
          videoPath: gesture['videoPath']!,
        ),
      ),
    );
  }

  Future<void> _openRecordingPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const GestureRecordScreen(),
      ),
    );

    // Perbarui tampilan setelah kembali dari proses rekaman.
    if (mounted) {
      setState(() {});
    }
  }

  Widget _buildGestureCard({
    required String gestureName,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xffD6E9FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/orang.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              gestureName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff0D7DE3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.play_arrow_outlined,
                    color: Colors.white,
                    size: 25,
                  ),
                  SizedBox(width: 2),
                  Text(
                    'View Video',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customGestures = AddGestureScreen.customGestures;

    return Scaffold(
      backgroundColor: const Color(0xFF0076CC),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Column(
                        children: [
                          Text(
                            'Sign Collections',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Tambahkan Gerakan\nSendiri',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 50),
                ],
              ),
            ),

            const SizedBox(height: 80),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // Empat gerakan bawaan.
                  ...List.generate(
                    gestureList.length,
                    (index) => _buildGestureCard(
                      gestureName: gestureList[index],
                      onPressed: () {
                        _openGesturePage(context, index);
                      },
                    ),
                  ),

                  // Gerakan yang dibuat sendiri.
                  if (customGestures.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.only(
                        top: 8,
                        bottom: 16,
                        left: 4,
                      ),
                      child: Text(
                        'Gerakan Saya',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    ...List.generate(
                      customGestures.length,
                      (index) => _buildGestureCard(
                        gestureName:
                            customGestures[index]['gestureName']!,
                        onPressed: () {
                          _openCustomGesture(index);
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),

      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,

      floatingActionButton: GestureDetector(
        onTap: _openRecordingPage,
        child: Container(
          width: 90,
          height: 90,
          margin: const EdgeInsets.only(bottom: 20),
          decoration: const BoxDecoration(
            color: Color(0xFF0067B8),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0xFF004A87),
                blurRadius: 0,
                spreadRadius: 0,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Transform.translate(
            offset: const Offset(0, 4),
            child: Image.asset(
              'assets/images/add.png',
              width: 90,
              height: 90,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
