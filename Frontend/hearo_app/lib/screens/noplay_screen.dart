import 'package:flutter/material.dart';
import '../services/api_service.dart';

class NoPlayScreen extends StatelessWidget {
  const NoPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF087EDA),
      body: Center(child: Text('NOPlay pending implementation')),
    );
  }
}
