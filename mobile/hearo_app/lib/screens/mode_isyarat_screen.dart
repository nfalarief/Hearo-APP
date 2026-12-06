import 'package:flutter/material.dart';
import '../widgets/assistant_chat_view.dart';

class ModeIsyaratScreen extends StatelessWidget {
  const ModeIsyaratScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AssistantChatView(
      modeLabel: 'Mode Isyarat',
      quickPrompts: [
        'Halo Hearo',
        'Saya mau belajar huruf',
        'Cara menggunakan Hearo Sign',
        '/gambar bahasa isyarat halo',
      ],
    );
  }
}
