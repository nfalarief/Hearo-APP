
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'gesture_record_screen.dart';
import 'gesture_label_screen.dart';

class GestureSelesaiRecordScreen extends StatefulWidget {
  final String videoPath;

  const GestureSelesaiRecordScreen({
    super.key,
    required this.videoPath,
  });

  @override
  State<GestureSelesaiRecordScreen> createState() =>
      _GestureSelesaiRecordScreenState();
}

class _GestureSelesaiRecordScreenState
    extends State<GestureSelesaiRecordScreen> {
  VideoPlayerController? _videoController;

  bool _isVideoReady = false;
  bool _isProcessing = false;
  String? _videoError;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  // MEMUAT VIDEO REKAMAN
  Future<void> _initializeVideo() async {
    try {
      final file = File(widget.videoPath);

      if (!await file.exists()) {
        throw Exception('Video tidak ditemukan');
      }

      final controller =
          VideoPlayerController.file(file);

      _videoController = controller;

      await controller.initialize();
      await controller.setLooping(true);

      if (!mounted) return;

      setState(() {
        _isVideoReady = true;
      });
    } catch (e) {
      debugPrint('Video error: $e');

      if (!mounted) return;

      setState(() {
        _videoError = 'Tidak dapat memuat video rekaman';
      });
    }
  }

  // GUNAKAN REKAMAN
  Future<void> _useRecording() async {
    if (_isProcessing || !_isVideoReady) return;

    setState(() {
      _isProcessing = true;
    });

    await _videoController?.pause();

    if (!mounted) return;

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GestureLabelScreen(
            videoPath: widget.videoPath,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Open label screen error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuka halaman label gerakan'),
        ),
      );
    }

    if (!mounted) return;

    setState(() {
      _isProcessing = false;
    });
  }

  // REKAM ULANG
  Future<void> _recordAgain() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      await _videoController?.dispose();
      _videoController = null;

      final file = File(widget.videoPath);

      if (await file.exists()) {
        await file.delete();
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const GestureRecordScreen(),
        ),
      );
    } catch (e) {
      debugPrint('Record again error: $e');

      if (!mounted) return;

      setState(() {
        _isProcessing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memulai rekaman ulang'),
        ),
      );
    }
  }

  // KEMBALI KE HALAMAN SEBELUMNYA
  Future<void> _goBack() async {
    if (_isProcessing) return;

    await _videoController?.pause();

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0076CC),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            SizedBox(
              height: 64,
              child: Row(
                children: [
                  IconButton(
                    onPressed: _goBack,
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Tinjau rekaman',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // JUDUL
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Text(
                'Periksa gerakanmu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // PREVIEW VIDEO
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 4 / 4.2,
                  child: _buildVideoPreview(),
                ),
              ),
            ),

            // KETERANGAN
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text(
                'Pastikan tangan dan wajah terlihat jelas sebelum menyimpan gerakan ini.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Text(
                'Pratinjau visual • media contoh',
                style: TextStyle(
                  color: Color.fromARGB(255, 255, 255, 255),
                  fontSize: 14,
                ),
              ),
            ),

            const Spacer(),

            // PANEL TOMBOL
            Container(
              margin: const EdgeInsets.fromLTRB(
                20, 12, 20, 8,
              ),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  // GUNAKAN REKAMAN
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed:
                          _isVideoReady && !_isProcessing
                              ? _useRecording
                              : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF0868B5),
                        disabledBackgroundColor:
                            const Color(0xFF8AB7D8),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Gunakan rekaman',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // REKAM ULANG
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed:
                          !_isProcessing ? _recordAgain : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFFF2F7FC),
                        foregroundColor:
                            const Color(0xFF162B45),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Rekam ulang',
                        style: TextStyle(
                          fontSize: 16,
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
    );
  }

  // PREVIEW VIDEO
  Widget _buildVideoPreview() {
    if (_videoError != null) {
      return Container(
        color: Colors.black,
        alignment: Alignment.center,
        child: Text(
          _videoError!,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    final controller = _videoController;

    if (!_isVideoReady ||
        controller == null ||
        !controller.value.isInitialized) {
      return Container(
        color: Colors.black,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(
          color: Colors.white,
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          if (controller.value.isPlaying) {
            controller.pause();
          } else {
            controller.play();
          }
        });
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: controller.value.size.width,
                height: controller.value.size.height,
                child: VideoPlayer(controller),
              ),
            ),
          ),

          if (!controller.value.isPlaying)
            Container(
              width: 54,
              height: 54,
              decoration: const BoxDecoration(
                color: Colors.black45,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 36,
              ),
            ),
        ],
      ),
    );
  }
}
