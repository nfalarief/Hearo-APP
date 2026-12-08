
import 'package:flutter/material.dart';
import 'add_gesture_screen.dart';
import 'gesture_tersimpan_screen.dart';

class GestureLabelScreen extends StatefulWidget {
  final String videoPath;
  final String? initialGestureName;

  const GestureLabelScreen({
    super.key,
    required this.videoPath,
    this.initialGestureName,
  });

  @override
  State<GestureLabelScreen> createState() =>
      _GestureLabelScreenState();
}

class _GestureLabelScreenState extends State<GestureLabelScreen> {
  final TextEditingController _nameController =
      TextEditingController();

  final FocusNode _nameFocusNode = FocusNode();

  bool _isProcessing = false;

  final List<String> _exampleNames = [
    'Terima kasih',
    'Salam',
    'Sampai nanti',
  ];

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialGestureName ?? '';
  }

  void _selectExample(String name) {
    _nameController.text = name;
    _nameController.selection = TextSelection.fromPosition(
      TextPosition(offset: _nameController.text.length),
    );
  }

  void _clearName() {
    _nameController.clear();
    _nameFocusNode.requestFocus();
  }

  // SIMPAN GERAKAN KE KOLEKSI
  Future<void> _saveGesture() async {
    final gestureName = _nameController.text.trim();

    if (gestureName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan masukkan nama gerakan terlebih dahulu',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      _nameFocusNode.requestFocus();
      return;
    }

    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    FocusScope.of(context).unfocus();

    // SIMPAN ATAU PERBARUI DATA KOLEKSI
    AddGestureScreen.addCustomGesture(
      gestureName: gestureName,
      videoPath: widget.videoPath,
    );

    // LANJUT KE HALAMAN GERAKAN TERSIMPAN
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => GestureTersimpanScreen(
          gestureName: gestureName,
          videoPath: widget.videoPath,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0076CC),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            SizedBox(
              height: 64,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        widget.initialGestureName != null
                            ? 'Ubah nama gerakan'
                            : 'Nama gerakan',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // KONTEN
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  28, 8, 28, 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.initialGestureName != null
                          ? 'Ubah nama gerakan'
                          : 'Beri nama gerakan',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Gunakan nama singkat agar gerakan mudah ditemukan di koleksi pribadi.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // INPUT NAMA
                    Container(
                      height: 55,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F8FC),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _nameController,
                              focusNode: _nameFocusNode,
                              textCapitalization:
                                  TextCapitalization.sentences,
                              style: const TextStyle(
                                color: Color(0xFF162B45),
                                fontSize: 14,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Nama gerakan',
                                hintStyle: TextStyle(
                                  color: Color(0xFF777F88),
                                  fontSize: 16,
                                ),
                                border: InputBorder.none,
                                isCollapsed: true,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _clearName,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Kosongkan',
                              style: TextStyle(
                                color: Color(0xFF0868B5),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),
                    const Text(
                      'Atau pilih nama contoh',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // NAMA CONTOH
                    Row(
                      children: _exampleNames.map((name) {
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 5),
                            child: GestureDetector(
                              onTap: () => _selectExample(name),
                              child: Container(
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF4F8FC),
                                  borderRadius:
                                      BorderRadius.circular(10),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 5,
                                    ),
                                    child: Text(
                                      name,
                                      style: const TextStyle(
                                        color: Color(0xFF162B45),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            // TOMBOL SIMPAN
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: const Color(0xFF0076CC),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed:
                        _isProcessing ? null : _saveGesture,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0868B5),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Simpan gerakan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
