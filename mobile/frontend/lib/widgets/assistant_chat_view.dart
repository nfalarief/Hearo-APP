import 'dart:convert';
import 'package:flutter/material.dart';
import '../screens/angka_screen.dart';
import '../screens/beginner_screen.dart';
import '../screens/learn_screen.dart';
import '../services/api_service.dart';

/// Tampilan chat AI terpadu untuk Mode Isyarat dan Mode Suara & Teks.
/// Terhubung ke MyChatBot (:8000) dengan fallback otomatis ke Next.js (/api/v1/chat).
class AssistantChatView extends StatefulWidget {
  final String modeLabel;
  final List<String> quickPrompts;

  const AssistantChatView({
    super.key,
    required this.modeLabel,
    required this.quickPrompts,
  });

  @override
  State<AssistantChatView> createState() => _AssistantChatViewState();
}

class _AssistantChatViewState extends State<AssistantChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _messages = [];
  bool _isSending = false;
  String? _sessionId;

  Future<void> _sendMessage([String? presetText]) async {
    final userText = (presetText ?? _messageController.text).trim();
    if (userText.isEmpty || _isSending) return;

    if (presetText == null) {
      _messageController.clear();
    }

    setState(() {
      _messages.add({'role': 'user', 'content': userText});
      _isSending = true;
    });
    _scrollToBottom();

    // Cek apakah user meminta langsung membuka halaman belajar
    final lower = userText.toLowerCase();
    Widget? targetScreen;
    if (lower.contains('belajar huruf') || lower == 'huruf') {
      targetScreen = const BeginnerScreen();
    } else if (lower.contains('belajar angka')) {
      targetScreen = const AngkaScreen();
    } else if (lower.contains('buka learn') || lower.contains('halaman belajar')) {
      targetScreen = const LearnScreen();
    }

    final history = _messages
        .map((m) => {
              'role': (m['role'] ?? 'user').toString(),
              'content': (m['content'] ?? '').toString(),
            })
        .where((m) => m['content']!.isNotEmpty)
        .toList();

    final result = await ApiService.sendSmartAssistantMessage(
      history: history,
      latestMessage: userText,
      sessionId: _sessionId,
    );

    if (!mounted) return;

    setState(() {
      _isSending = false;
      if (result.success && result.data != null) {
        _sessionId = result.data['sessionId']?.toString() ?? _sessionId;
        final reply =
            result.data['reply']?.toString() ?? 'Baik, ada lagi yang bisa dibantu?';
        final imageUrl = result.data['image_url']?.toString();
        _messages.add({
          'role': 'assistant',
          'content': reply,
          if (imageUrl != null && imageUrl.isNotEmpty) 'image_url': imageUrl,
        });
      } else if (targetScreen != null) {
        _messages.add({
          'role': 'assistant',
          'content': 'Baik! Kita mulai dari halaman belajar ya.',
        });
      } else {
        _messages.add({
          'role': 'assistant',
          'content':
              result.errorMessage ?? 'Maaf, server belum dapat merespons.',
        });
      }
    });
    _scrollToBottom();

    if (targetScreen != null && mounted) {
      final screen = targetScreen;
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          );
        }
      });
    }
  }

  void _showQuickActions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF102A43),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Saran Cepat (${widget.modeLabel})',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.quickPrompts
                    .map(
                      (prompt) => ActionChip(
                        label: Text(prompt),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _sendMessage(prompt);
                        },
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _messages.clear();
                      _sessionId = null;
                    });
                  },
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: const Text(
                    'Mulai Percakapan Baru',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white38),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF007EDA),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        children: [
                          const Text(
                            "Hearo Assistant",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            widget.modeLabel,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const SizedBox(height: 15),

            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xff102A43),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(35),
                  ),
                ),
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 24, bottom: 10),
                      child: Text(
                        "Apa yang perlu\nsaya bantu?",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                    ),

                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final msg = _messages[index];
                          final bool isUser = msg['role'] == 'user';
                          final String? imageUrl =
                              msg['image_url']?.toString();

                          return Align(
                            alignment: isUser
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.75,
                              ),
                              decoration: BoxDecoration(
                                color: isUser
                                    ? const Color(0xFFD6EEFF)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (imageUrl != null &&
                                      imageUrl.contains('base64,'))
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        child: Image.memory(
                                          base64Decode(
                                            imageUrl.split('base64,').last,
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  Text(
                                    (msg['content'] ?? '').toString(),
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontSize: 15,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    if (_isSending)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(
                                color: Colors.white70,
                                strokeWidth: 2,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Hearo sedang mengetik...',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                      child: Row(
                        children: [
                          Container(
                            width: 45,
                            height: 45,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.add, color: Colors.white),
                              onPressed: _showQuickActions,
                            ),
                          ),
                          const SizedBox(width: 12),

                          Expanded(
                            child: Container(
                              height: 50,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Center(
                                child: TextField(
                                  controller: _messageController,
                                  onSubmitted: (_) => _sendMessage(),
                                  decoration: const InputDecoration(
                                    hintText: "Type your message",
                                    hintStyle: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 15,
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          Container(
                            width: 45,
                            height: 45,
                            decoration: const BoxDecoration(
                              color: Color(0xff007EDA),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.send_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              onPressed: _isSending ? null : () => _sendMessage(),
                            ),
                          ),
                        ],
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
