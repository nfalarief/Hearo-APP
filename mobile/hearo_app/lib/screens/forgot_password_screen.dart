
import 'package:flutter/material.dart';
import 'otp_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController =
      TextEditingController();

  static const Color primaryBlue = Color(0xFF007EDA);
  static const Color darkBlue = Color(0xFF0067B8);

  bool _emailError = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // VALIDASI EMAIL
  void _sendCode() {
    final email = _emailController.text.trim();

    final isValid = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email);

    if (!isValid) {
      setState(() {
        _emailError = true;
      });
      return;
    }

    setState(() {
      _emailError = false;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OtpScreen(email: email),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryBlue,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // TITLE
              const Text(
                'Forgot\npassword?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                ),
              ),

              const SizedBox(height: 26),

              // EMAIL FIELD
              SizedBox(
                height: 44,
                child: TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(fontSize: 12),
                  onChanged: (value) {
                    if (_emailError) {
                      setState(() {
                        _emailError = false;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF2F2F2),
                    hintText: 'Enter your email address',
                    hintStyle: const TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                    prefixIcon: const Icon(
                      Icons.email,
                      color: Colors.black54,
                      size: 17,
                    ),
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: _emailError
                            ? Colors.red
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: _emailError
                            ? Colors.red
                            : primaryBlue,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),

              // ERROR MESSAGE
              if (_emailError) ...[
                const SizedBox(height: 7),
                const Text(
                  'Masukkan alamat email yang valid.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
              ],

              const SizedBox(height: 8),

              // DESCRIPTION
              const Text(
                '* We will send you a message to set or reset\nyour password.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  height: 1.3,
                ),
              ),

              const SizedBox(height: 43),

              // SEND CODE BUTTON
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _sendCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkBlue,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: Text(
                    _emailError ? 'Masukkan email' : 'Send Code',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 115),

              // BACK TO LOGIN
              Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Kembali ke halaman masuk',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
