import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../services/voice_settings_service.dart';

class MemoryAudioButton extends StatefulWidget {
  const MemoryAudioButton({super.key, required this.word});

  final String word;

  @override
  State<MemoryAudioButton> createState() => _MemoryAudioButtonState();
}

class _MemoryAudioButtonState extends State<MemoryAudioButton> {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;
  bool _ttsInitialized = false;

  Future<void> _togglePlayback() async {
    if (_isSpeaking) {
      await _flutterTts.stop();
      if (mounted) {
        setState(() {
          _isSpeaking = false;
        });
      }
      return;
    }

    try {
      if (!_ttsInitialized) {
        await _flutterTts.awaitSpeakCompletion(true);
        _flutterTts.setCompletionHandler(() {
          if (mounted) {
            setState(() {
              _isSpeaking = false;
            });
          }
        });
        _flutterTts.setCancelHandler(() {
          if (mounted) {
            setState(() {
              _isSpeaking = false;
            });
          }
        });
        _ttsInitialized = true;
      }

      final settings = await VoiceSettingsService.applyToTts(_flutterTts);
      if (!mounted) return;

      if (!settings.listenMode) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Listen Mode nonaktif. Aktifkan di menu Account untuk memutar suara.',
            ),
          ),
        );
        return;
      }

      setState(() {
        _isSpeaking = true;
      });

      final result = await _flutterTts.speak(widget.word);
      if (!mounted) return;

      setState(() {
        _isSpeaking = false;
      });

      if (result != 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memutar suara pada perangkat ini.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSpeaking = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyuarakan kata: $e')));
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: _togglePlayback,
      icon: Icon(
        _isSpeaking ? Icons.stop : Icons.volume_up,
        color: const Color.fromARGB(255, 40, 55, 168),
        size: 19,
      ),
      label: const Text(
        'Putar audio kata',
        style: TextStyle(
          color: Color.fromARGB(255, 40, 55, 168),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
