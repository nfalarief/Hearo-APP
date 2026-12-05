import 'package:flutter/material.dart';
import 'gesture1_screen.dart';
import 'gesture2_screen.dart';
import 'gesture3_screen.dart';
import 'gesture4_screen.dart';
import '../services/api_service.dart';

class AddGestureScreen extends StatefulWidget {
  const AddGestureScreen({super.key});

  @override
  State<AddGestureScreen> createState() => _AddGestureScreenState();
}

class _AddGestureScreenState extends State<AddGestureScreen> {
  final List<String> _defaultGestures = [
    "Kicau Mania",
    "Atas Bawah Cantik",
    "Kamu Kepo Sekali",
    "Putar Badan Dikit",
  ];

  List<Map<String, dynamic>> _customGestures = [];

  @override
  void initState() {
    super.initState();
    _loadCustomGestures();
  }

  Future<void> _loadCustomGestures() async {
    final result = await ApiService.getGestures();
    if (!mounted) return;
    if (result.success && result.data is List) {
      setState(() {
        _customGestures = List<Map<String, dynamic>>.from(result.data as List);
      });
    }
  }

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

  void _showCustomGestureDetail(Map<String, dynamic> gesture) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(gesture['gestureName']?.toString() ?? 'Gesture'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (gesture['description'] != null &&
                gesture['description'].toString().isNotEmpty)
              Text(gesture['description'].toString()),
            const SizedBox(height: 8),
            Text(
              'Status: ${gesture['status'] ?? 'PENDING'}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showAddGestureDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Gerakan Sendiri'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Gerakan',
                hintText: 'Contoh: Selamat Pagi',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: 'Deskripsi (opsional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.length < 2) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Nama gerakan minimal 2 karakter.'),
                  ),
                );
                return;
              }
              Navigator.pop(ctx);
              final result = await ApiService.addGesture(
                gestureName: name,
                description: descController.text.trim().isEmpty
                    ? null
                    : descController.text.trim(),
              );
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    result.success
                        ? 'Gerakan berhasil diajukan ke server!'
                        : result.errorMessage ?? 'Gagal menyimpan gerakan.',
                  ),
                ),
              );
              if (result.success) {
                _loadCustomGestures();
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalCount = _defaultGestures.length + _customGestures.length;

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
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  bottom: 110,
                ),
                itemCount: totalCount,
                itemBuilder: (context, index) {
                  final bool isDefault = index < _defaultGestures.length;
                  final String title = isDefault
                      ? _defaultGestures[index]
                      : (_customGestures[index - _defaultGestures.length]
                                  ['gestureName'] ??
                              'Gesture')
                          .toString();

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
                            title,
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
                              if (isDefault) {
                                _openGesturePage(context, index);
                              } else {
                                _showCustomGestureDetail(
                                  _customGestures[index - _defaultGestures.length],
                                );
                              }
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
      floatingActionButton: GestureDetector(
        onTap: _showAddGestureDialog,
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
