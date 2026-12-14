
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'package:hearo_app/screens/about_application_screen.dart';
import 'package:hearo_app/screens/login_screen.dart';
import 'package:hearo_app/screens/data_diri_screen.dart';
import 'package:hearo_app/screens/syarat_screen.dart';
import 'package:hearo_app/screens/change_password_screen.dart';

import 'package:hearo_app/services/api_service.dart';
import 'package:hearo_app/services/voice_settings_service.dart';

class HomeDrawer extends StatefulWidget {
  const HomeDrawer({super.key});

  @override
  State<HomeDrawer> createState() => _HomeDrawerState();
}

class _HomeDrawerState extends State<HomeDrawer> {
  // WARNA
  final Color primaryBlue = const Color(0xFF007EDA);
  final Color cardColor = const Color(0xFFF7F4E9);
  final Color iconBlue = const Color(0xFF0797D8);

  // STATUS PENGATURAN SUARA
  bool isListenMode = true;
  AiVoiceType selectedVoice = AiVoiceType.boy;

  Map<String, String>? userData;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadVoiceSettings();
  }

  Future<void> _loadVoiceSettings() async {
    final settings = await VoiceSettingsService.load();

    if (!mounted) return;

    setState(() {
      isListenMode = settings.listenMode;
      selectedVoice = settings.selectedVoice;
    });
  }

  Future<void> _toggleListenMode(bool val) async {
    setState(() {
      isListenMode = val;
    });

    await VoiceSettingsService.setListenMode(val);
  }

  Future<void> _selectVoice(AiVoiceType voice, bool val) async {
    if (!isListenMode) return;

    if (!val) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pilih suara lain untuk mengganti, atau matikan Listen Mode untuk menonaktifkan semua suara.',
          ),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      selectedVoice = voice;
    });

    await VoiceSettingsService.setSelectedVoice(voice);
  }

  // MEMUAT DATA PENGGUNA
  Future<void> _loadUser() async {
    final result = await ApiService.getMe();

    if (!mounted) return;

    if (result.success && result.data != null) {
      setState(() {
        userData = {
          'name': result.data['fullName'] ??
              result.data['username'] ??
              'Hearo User',
          'email': result.data['email'] ?? '',
        };
      });
    }
  }

  // MEMBUKA HALAMAN DATA DIRI
  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DataDiriScreen(),
      ),
    );

    if (!mounted) return;

    _loadUser();
  }

  // MEMBUKA HALAMAN SYARAT DAN KETENTUAN
  void _openSyarat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SyaratScreen(),
      ),
    );
  }

  // MEMBUKA HALAMAN TENTANG APLIKASI
  void _openAboutApplication() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AboutApplicationScreen(),
      ),
    );
  }

  // DIALOG MENU YANG BELUM TERHUBUNG
  void _showUnavailable(String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: const Text(
          "Halaman ini belum tersedia.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup"),
          ),
        ],
      ),
    );
  }

  // LOGOUT
  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun Hearo?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Keluar',
              style: TextStyle(
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ApiService.logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width,
      backgroundColor: primaryBlue,
      elevation: 0,
      child: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 10,
              ),
              child: SizedBox(
                height: 42,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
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
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                    const Text(
                      "Account",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ISI HALAMAN
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  12,
                  10,
                  12,
                  20,
                ),
                child: Column(
                  children: [
                    // PROFIL PENGGUNA
                    Column(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 31,
                              backgroundColor: Colors.white,
                              child: CircleAvatar(
                                radius: 28,
                                backgroundColor:
                                    const Color(0xFFB9D5E8),
                                child: Text(
                                  (userData?['name'] ?? 'H').isNotEmpty
                                      ? (userData?['name'] ?? 'H')[0]
                                          .toUpperCase()
                                      : 'H',
                                  style: const TextStyle(
                                    color: Color(0xFF102A43),
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 19,
                                height: 19,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF48A111),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: primaryBlue,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.check,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          userData?['name'] ?? 'Hearo User',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          userData?['email'] ?? 'email@example.com',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    // DATA PRIBADI
                    _buildMenuCard(
                      children: [
                        _buildMenuItem(
                          icon: Icons.badge_outlined,
                          title: "Data Pribadi",
                          onTap: _openProfile,
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    // PENGATURAN SUARA
                    _buildMenuCard(
                      children: [
                        _buildToggleCard(
                          title: "Listen Mode",
                          subtitle: "text-to-speech\nspeech-to-text",
                          icon: Icons.hearing,
                          value: isListenMode,
                          onChanged: _toggleListenMode,
                        ),
                        _buildToggleCard(
                          title: "Boy's Voice",
                          subtitle: "AI Voice",
                          icon: Icons.graphic_eq,
                          value: isListenMode &&
                              selectedVoice == AiVoiceType.boy,
                          enabled: isListenMode,
                          onChanged: (val) =>
                              _selectVoice(AiVoiceType.boy, val),
                        ),
                        _buildToggleCard(
                          title: "Adult Male Voice",
                          subtitle: "AI Voice",
                          icon: Icons.graphic_eq,
                          value: isListenMode &&
                              selectedVoice == AiVoiceType.adultMale,
                          enabled: isListenMode,
                          onChanged: (val) =>
                              _selectVoice(AiVoiceType.adultMale, val),
                        ),
                        _buildToggleCard(
                          title: "Girl's Voice",
                          subtitle: "AI Voice",
                          icon: Icons.graphic_eq,
                          value: isListenMode &&
                              selectedVoice == AiVoiceType.girl,
                          enabled: isListenMode,
                          onChanged: (val) =>
                              _selectVoice(AiVoiceType.girl, val),
                        ),
                        _buildToggleCard(
                          title: "Adult Female Voice",
                          subtitle: "AI Voice",
                          icon: Icons.graphic_eq,
                          value: isListenMode &&
                              selectedVoice == AiVoiceType.adultFemale,
                          enabled: isListenMode,
                          onChanged: (val) =>
                              _selectVoice(AiVoiceType.adultFemale, val),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // BAGIAN KEAMANAN
                    _buildSectionLabel("Keamanan"),

                    _buildMenuCard(
                      children: [
                        _buildMenuItem(
                          icon: Icons.lock_outline,
                          title: "Atur Kata Sandi",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ChangePasswordScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMenuDivider(),
                        _buildMenuItem(
                          icon: Icons.security,
                          title: "Privasi & Keamanan",
                          onTap: () {
                            _showUnavailable("Privasi & Keamanan");
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // BAGIAN INFORMASI
                    _buildSectionLabel("Informasi"),

                    _buildMenuCard(
                      children: [
                        _buildMenuItem(
                          icon: Icons.support_agent,
                          title: "Pusat Bantuan",
                          onTap: () {
                            _showUnavailable("Pusat Bantuan");
                          },
                        ),
                        _buildMenuDivider(),
                        _buildMenuItem(
                          icon: Icons.info_outline,
                          title: "Tentang Aplikasi",
                          onTap: _openAboutApplication,
                        ),
                        _buildMenuDivider(),
                        _buildMenuItem(
                          icon: Icons.description_outlined,
                          title: "Syarat & Ketentuan",
                          onTap: _openSyarat,
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // TOMBOL KELUAR
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _logout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF6666),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        icon: const Icon(
                          Icons.logout,
                          color: Colors.white,
                          size: 20,
                        ),
                        label: const Text(
                          "Keluar",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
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

  // JUDUL BAGIAN
  Widget _buildSectionLabel(String title) {
    return Container(
      width: double.infinity,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(
        left: 7,
        bottom: 9,
      ),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // KARTU MENU
  Widget _buildMenuCard({
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  // ITEM MENU
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 2,
          vertical: 9,
        ),
        child: Row(
          children: [
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: iconBlue,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 21,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Colors.black54,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // PEMBATAS ITEM MENU
  Widget _buildMenuDivider() {
    return const Divider(
      height: 1,
      thickness: 0.5,
      color: Colors.black12,
      indent: 48,
    );
  }

  // PENGATURAN TOGGLE SUARA
  Widget _buildToggleCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    bool enabled = true,
    required ValueChanged<bool>? onChanged,
  }) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 2,
          vertical: 5,
        ),
        child: Row(
          children: [
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: iconBlue,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.black54,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            CupertinoSwitch(
              value: value,
              activeTrackColor: const Color(0xFF0D7DE3),
              onChanged: enabled ? onChanged : null,
            ),
          ],
        ),
      ),
    );
  }
}
