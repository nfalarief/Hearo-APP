
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState
    extends State<ChangePasswordScreen> {
  final TextEditingController _currentPasswordController =
      TextEditingController();

  final TextEditingController _newPasswordController =
      TextEditingController();

  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  // VALIDASI PASSWORD
  bool get _hasMinLength =>
      _newPasswordController.text.length >= 8;

  bool get _hasNumber =>
      RegExp(r'[0-9]').hasMatch(_newPasswordController.text);

  bool get _hasSpecialCharacter =>
      RegExp(r'[!@#$%^&*()]')
          .hasMatch(_newPasswordController.text);

  // VALIDASI FORM
  void _submitPassword() async {
    final currentPassword = _currentPasswordController.text;
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (currentPassword.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) {
      _showMessage("Semua kolom kata sandi wajib diisi.");
      return;
    }

    if (!_hasMinLength || !_hasNumber || !_hasSpecialCharacter) {
      _showMessage("Kata sandi belum memenuhi persyaratan.");
      return;
    }

    if (newPassword != confirmPassword) {
      _showMessage("Konfirmasi kata sandi tidak sesuai.");
      return;
    }

    if (currentPassword == newPassword) {
      _showMessage("Kata sandi baru harus berbeda dari kata sandi saat ini.");
      return;
    }

    setState(() {});
    
    final result = await ApiService.updateProfile(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );

    if (!mounted) return;

    _showMessage(
      result.success
          ? 'Kata sandi berhasil diperbarui!'
          : result.errorMessage ?? 'Gagal memperbarui kata sandi.',
    );

    if (result.success) {
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    }
  }

  // PESAN
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0076CC),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              height: 55,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // TOMBOL KEMBALI
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(30),
                      child: const Padding(
                        padding: EdgeInsets.all(5),
                        child: Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ),

                  // JUDUL
                  const Text(
                    "Change Password",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // BODY
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  24,
                  17,
                  24,
                  25,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SUBTITLE
                    const Text(
                      "Pastikan kata sandi baru Anda kuat.",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // KATA SANDI SAAT INI
                    _buildLabel("Kata Sandi Saat Ini"),

                    const SizedBox(height: 7),

                    _buildPasswordField(
                      controller: _currentPasswordController,
                      hint: "Masukkan kata sandi saat ini",
                      obscure: _obscureCurrent,
                      onToggle: () {
                        setState(() {
                          _obscureCurrent = !_obscureCurrent;
                        });
                      },
                    ),

                    const SizedBox(height: 17),

                    // KATA SANDI BARU
                    _buildLabel("Kata Sandi Baru"),

                    const SizedBox(height: 7),

                    _buildPasswordField(
                      controller: _newPasswordController,
                      hint: "Masukkan kata sandi baru",
                      obscure: _obscureNew,
                      onChanged: (_) {
                        setState(() {});
                      },
                      onToggle: () {
                        setState(() {
                          _obscureNew = !_obscureNew;
                        });
                      },
                    ),

                    const SizedBox(height: 17),

                    // KONFIRMASI PASSWORD
                    _buildLabel("Konfirmasi Kata Sandi Baru"),

                    const SizedBox(height: 7),

                    _buildPasswordField(
                      controller: _confirmPasswordController,
                      hint: "Ulangi kata sandi baru",
                      obscure: _obscureConfirm,
                      onToggle: () {
                        setState(() {
                          _obscureConfirm = !_obscureConfirm;
                        });
                      },
                    ),

                    const SizedBox(height: 18),

                    // PERSYARATAN KATA SANDI
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(
                        14,
                        14,
                        14,
                        16,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F4F4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Persyaratan Kata Sandi:",
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          const SizedBox(height: 9),

                          _buildRequirement(
                            _hasMinLength,
                            "Minimal 8 karakter",
                          ),

                          _buildRequirement(
                            _hasNumber,
                            "Mengandung angka (0-9)",
                          ),

                          _buildRequirement(
                            _hasSpecialCharacter,
                            "Mengandung simbol khusus (@#\$%^&*)",
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 19),

                    // TOMBOL PERBARUI KATA SANDI
                    SizedBox(
                      width: double.infinity,
                      height: 43,
                      child: ElevatedButton.icon(
                        onPressed: _submitPassword,
                        icon: const Icon(
                          Icons.history,
                          color: Colors.white,
                          size: 18,
                        ),
                        label: const Text(
                          "Perbarui Kata Sandi",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00632E),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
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

  // LABEL INPUT
  Widget _buildLabel(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  // INPUT PASSWORD
  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
    ValueChanged<String>? onChanged,
  }) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        obscureText: obscure,
        onChanged: onChanged,
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xFF687568),
            fontSize: 14,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 10,
          ),
          suffixIcon: IconButton(
            onPressed: onToggle,
            icon: Icon(
              obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: Colors.black87,
              size: 19,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: Colors.black54,
              width: 0.7,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: Colors.black54,
              width: 0.7,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: Colors.white,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  // INDIKATOR PERSYARATAN PASSWORD
  Widget _buildRequirement(bool isValid, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Icon(
            isValid
                ? Icons.check_circle
                : Icons.radio_button_unchecked,
            size: 14,
            color: isValid
                ? const Color(0xFF48A111)
                : Colors.black87,
          ),

          const SizedBox(width: 7),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Color.fromARGB(255, 0, 0, 0),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
