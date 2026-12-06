
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'otp_success_screen.dart';

class OtpScreen extends StatefulWidget {
  final String email;

  const OtpScreen({
    super.key,
    required this.email,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const Color primaryBlue = Color(0xFF007EDA);
  static const Color darkBlue = Color(0xFF0067B8);

  final List<TextEditingController> _controllers =
      List.generate(4, (_) => TextEditingController());

  final List<FocusNode> _focusNodes =
      List.generate(4, (_) => FocusNode());

  bool _otpError = false;

  String get _otpCode =>
      _controllers.map((controller) => controller.text).join();

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }

    for (final node in _focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  void _onOtpChanged(String value, int index) {
    if (_otpError) {
      setState(() {
        _otpError = false;
      });
    }

    if (value.isNotEmpty && index < 3) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  void _verifyOtp() {
    if (_otpCode.length != 4) {
      setState(() {
        _otpError = true;
      });
      return;
    }

    // Validasi OTP menunggu koneksi backend.
    setState(() {
      _otpError = true;
    });
  }

  void _resendCode() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OtpSuccessScreen(
          email: widget.email,
        ),
      ),
    );
  }

  void _changeEmail() {
    Navigator.pop(context);
  }

  Widget _buildOtpField(int index) {
    return Expanded(
      child: Container(
        height: 50,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(7),
        ),
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 1,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: const InputDecoration(
            counterText: '',
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: (value) {
            _onOtpChanged(value, index);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryBlue,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 44),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 42),

              // TITLE
              const Text(
                'OTP Verification',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 2),

              // DESCRIPTION
              const Text(
                'Enter the verification code we just sent to your email address.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 15),

              // EMAIL INFORMATION
              const Text(
                'Kode dikirim ke email akun Anda.',
                style: TextStyle(
                  color: Color.fromARGB(255, 255, 255, 255),
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 34),

              // OTP INPUT
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(
                  horizontal: 1,
                  vertical: 1,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _otpError
                        ? Colors.red
                        : Colors.transparent,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: List.generate(
                    4,
                    (index) => _buildOtpField(index),
                  ),
                ),
              ),

              // ERROR MESSAGE
              if (_otpError) ...[
                const SizedBox(height: 12),
                const Text(
                  'Kode tidak valid atau kedaluwarsa.\n'
                  'Periksa kembali atau minta kode baru.',
                  style: TextStyle(
                    color: Color.fromARGB(255, 255, 255, 255),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],

              const SizedBox(height: 63),

              // VERIFY BUTTON
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkBlue,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: Text(
                    _otpError ? 'Masukkan ulang kode' : 'Verify',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // RESEND CODE
              Center(
                child: GestureDetector(
                  onTap: _resendCode,
                  child: const Text(
                    'Kirim ulang kode',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 17),

              // CHANGE EMAIL
              Center(
                child: GestureDetector(
                  onTap: _changeEmail,
                  child: const Text(
                    'Ganti alamat email',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
