import 'package:flutter/material.dart';
import '../widgets/assistant_chat_view.dart';

class ModeSuaraScreen extends StatelessWidget {
  const ModeSuaraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AssistantChatView(
      modeLabel: 'Mode Suara & Teks',
      quickPrompts: [
        'Halo Hearo',
        'Jelaskan fitur Hearo Voice',
        'Saya mau belajar angka',
        'Buka halaman belajar',
      ],
    );
  }
}
