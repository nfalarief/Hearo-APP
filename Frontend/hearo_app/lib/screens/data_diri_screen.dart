
import 'package:flutter/material.dart';
import 'package:hearo_app/services/api_service.dart';

class DataDiriScreen extends StatefulWidget {
  const DataDiriScreen({super.key});

  @override
  State<DataDiriScreen> createState() => _DataDiriScreenState();
}

class _DataDiriScreenState extends State<DataDiriScreen> {
  final TextEditingController _nameController =
      TextEditingController();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _phoneController =
      TextEditingController();

  String? _gender;
  DateTime? _birthDate;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  // MEMUAT DATA PENGGUNA
  Future<void> _loadUser() async {
    final result = await ApiService.getMe();

    if (!mounted) return;

    setState(() {
      if (result.success && result.data != null) {
        final user = result.data;
        _nameController.text = user['fullName'] ?? user['username'] ?? '';
        _emailController.text = user['email'] ?? '';
        _phoneController.text = user['phone'] ?? '';

        final savedGender = user['gender'];
        if (savedGender == 'Laki-Laki' || savedGender == 'Perempuan') {
          _gender = savedGender;
        }
        _birthDate = _parseDate(user['birthDate']);
      }
      _isLoading = false;
    });
  }

  // MEMBACA TANGGAL DARI DATA
  DateTime? _parseDate(String? value) {
    if (value == null || value.isEmpty) return null;

    try {
      final parts = value.split('/');

      if (parts.length == 3) {
        return DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      }

      return DateTime.tryParse(value);
    } catch (_) {
      return null;
    }
  }

  // FORMAT TANGGAL
  String _formatDate(DateTime? date) {
    if (date == null) return '';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day/$month/$year';
  }

  // PILIH TANGGAL LAHIR
  Future<void> _selectBirthDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Pilih Tanggal Lahir',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (selectedDate != null) {
      setState(() {
        _birthDate = selectedDate;
      });
    }
  }

  // TOMBOL UBAH FOTO
  void _changePhoto() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Fitur ubah foto profil belum dihubungkan.',
        ),
      ),
    );
  }

  // SIMPAN PERUBAHAN
  void _saveChanges() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama tidak boleh kosong.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final result = await ApiService.updateProfile(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.success
              ? 'Profil berhasil diperbarui!'
              : result.errorMessage ?? 'Gagal menyimpan profil.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF007BFF),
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
                    "Personal Data",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // BODY
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        45,
                        20,
                        25,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // FOTO PROFIL
                          Center(
                            child: Column(
                              children: [
                                Stack(
                                  children: [
                                    Container(
                                      width: 76,
                                      height: 76,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFFD6E0DC),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 3,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.person,
                                        size: 55,
                                        color: Color(0xFF34433F),
                                      ),
                                    ),

                                    // TOMBOL EDIT FOTO
                                    Positioned(
                                      right: -1,
                                      bottom: 0,
                                      child: GestureDetector(
                                        onTap: _changePhoto,
                                        child: Container(
                                          width: 26,
                                          height: 26,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF48A111),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 1.5,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.edit,
                                            color: Colors.white,
                                            size: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 9),

                                GestureDetector(
                                  onTap: _changePhoto,
                                  child: const Text(
                                    "Ubah Foto Profil",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 27),

                          // NAMA LENGKAP
                          _buildLabel("Nama Lengkap"),

                          const SizedBox(height: 6),

                          _buildTextField(
                            controller: _nameController,
                            hint: "Masukkan nama lengkap",
                            keyboardType: TextInputType.name,
                          ),

                          const SizedBox(height: 17),

                          // EMAIL
                          _buildLabel("Email"),

                          const SizedBox(height: 6),

                          _buildTextField(
                            controller: _emailController,
                            hint: "Masukkan email",
                            keyboardType: TextInputType.emailAddress,
                          ),

                          const SizedBox(height: 17),

                          // NOMOR TELEPON
                          _buildLabel("Nomor Telepon"),

                          const SizedBox(height: 6),

                          _buildTextField(
                            controller: _phoneController,
                            hint: "Masukkan nomor telepon",
                            keyboardType: TextInputType.phone,
                          ),

                          const SizedBox(height: 17),

                          // JENIS KELAMIN DAN TANGGAL LAHIR
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // JENIS KELAMIN
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel("Jenis Kelamin"),

                                    const SizedBox(height: 6),

                                    SizedBox(
                                      height: 43,
                                      child: DropdownButtonFormField<String>(
                                        value: _gender,
                                        isExpanded: true,
                                        hint: const Text(
                                          "Pilih",
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.black54,
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.keyboard_arrow_down,
                                          color: Colors.black87,
                                          size: 22,
                                        ),
                                        decoration: _fieldDecoration(),
                                        items: const [
                                          DropdownMenuItem(
                                            value: "Laki-Laki",
                                            child: Text(
                                              "Laki-Laki",
                                              style: TextStyle(
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                          DropdownMenuItem(
                                            value: "Perempuan",
                                            child: Text(
                                              "Perempuan",
                                              style: TextStyle(
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        ],
                                        onChanged: (value) {
                                          setState(() {
                                            _gender = value;
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 24),

                              // TANGGAL LAHIR
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel("Tanggal Lahir"),

                                    const SizedBox(height: 6),

                                    SizedBox(
                                      height: 43,
                                      child: TextField(
                                        readOnly: true,
                                        onTap: _selectBirthDate,
                                        controller: TextEditingController(
                                          text: _formatDate(_birthDate),
                                        ),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.black,
                                        ),
                                        decoration: _fieldDecoration().copyWith(
                                          hintText: "dd/mm/yyyy",
                                          hintStyle: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 19),

                          // TOMBOL SIMPAN PERUBAHAN
                          SizedBox(
                            width: double.infinity,
                            height: 39,
                            child: ElevatedButton.icon(
                              onPressed: _saveChanges,
                              icon: const Icon(
                                Icons.save_outlined,
                                color: Colors.white,
                                size: 19,
                              ),
                              label: const Text(
                                "Simpan Perubahan",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFF00632E),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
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

  // LABEL FORM
  Widget _buildLabel(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // DEKORASI INPUT
  InputDecoration _fieldDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(
          color: Color(0xFF48A111),
          width: 1.3,
        ),
      ),
    );
  }

  // TEXT FIELD
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required TextInputType keyboardType,
  }) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 13,
        ),
        decoration: _fieldDecoration().copyWith(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Colors.black45,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
