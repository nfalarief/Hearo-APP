import 'package:flutter/material.dart';
import 'gesture1_screen.dart';
import 'gesture2_screen.dart';
import 'gesture3_screen.dart';
import 'gesture4_screen.dart';

class AddGestureScreen extends StatelessWidget {
  const AddGestureScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    final List<String> gestureList = [
      "Kicau Mania",
      "Atas Bawah Cantik",
      "Kamu Kepo Sekali",
      "Putar Badan Dikit",
    ];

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
                            "Sign Collections",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Tambahkan Gerakan\nSendiri",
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
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: gestureList.length,
                itemBuilder: (context, index) {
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
                            gestureList[index],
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
                            onPressed: () {
                              _openGesturePage(context, index);
                            },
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
                                  "View Video",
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
                },
              ),
            ),
          ],
        ),
      ),

      floatingActionButtonLocation:
       FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        width: 90,
        height: 90,
        margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF0067B8),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF004A87),
            blurRadius: 0,
            spreadRadius: 0,
            offset: const Offset(0, 2),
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
    );
  }
}
