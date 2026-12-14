
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'add_gesture_screen.dart';
import 'gesture_label_screen.dart';

class GestureDetailScreen extends StatefulWidget {
  final String gestureName;
  final String videoPath;

  const GestureDetailScreen({
    super.key,
    required this.gestureName,
    required this.videoPath,
  });

  @override
  State<GestureDetailScreen> createState() =>
      _GestureDetailScreenState();
}

class _GestureDetailScreenState extends State<GestureDetailScreen> {
  VideoPlayerController? _videoController;

  bool _isVideoReady = false;
  String? _videoError;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  // MEMUAT VIDEO
  Future<void> _initializeVideo() async {
    try {
      final file = File(widget.videoPath);

      if (!await file.exists()) {
        throw Exception('Video tidak ditemukan');
      }

      final controller = VideoPlayerController.file(file);
      _videoController = controller;

      await controller.initialize();
      await controller.setLooping(true);

      if (!mounted) return;

      setState(() {
        _isVideoReady = true;
      });
    } catch (e) {
      debugPrint('Video detail error: $e');

      if (!mounted) return;

      setState(() {
        _videoError = 'Tidak dapat memuat video gerakan';
      });
    }
  }

  // PUTAR / JEDA VIDEO
  Future<void> _toggleVideo() async {
    final controller = _videoController;

    if (!_isVideoReady ||
        controller == null ||
        !controller.value.isInitialized) {
      return;
    }

    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _editName(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => GestureLabelScreen(
          videoPath: widget.videoPath,
          initialGestureName: widget.gestureName,
        ),
      ),
    );
  }

  void _backToCollection(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const AddGestureScreen(),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String videoFileName =
        widget.videoPath.split('/').last;

    return Scaffold(
      backgroundColor: const Color(0xFF0076CC),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => _backToCollection(context),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ),
                  const Text(
                    'Detail gerakan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // KONTEN UTAMA
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),

                    // NAMA GERAKAN
                    Text(
                      widget.gestureName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // PREVIEW GERAKAN
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: _buildVideoPreview(videoFileName),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // KARTU KOLEKSI PRIBADI
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Koleksi pribadi',
                            style: TextStyle(
                              color: Color(0xFF162B45),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Tersimpan dalam sesi prototipe ini.',
                            style: TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // KARTU TOMBOL BAWAH
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: () => _editName(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0076CC),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Ubah nama',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () => _backToCollection(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF3F5F8),
                          foregroundColor: const Color(0xFF162B45),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Kembali ke koleksi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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

  // PREVIEW VIDEO
  Widget _buildVideoPreview(String videoFileName) {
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
        color: const Color(0xFFF4F6FA),
        alignment: Alignment.center,
        child: const CircularProgressIndicator(
          color: Color(0xFF0076CC),
        ),
      );
    }

    return GestureDetector(
      onTap: _toggleVideo,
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
