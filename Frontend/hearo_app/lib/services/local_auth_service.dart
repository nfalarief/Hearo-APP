
import 'package:shared_preferences/shared_preferences.dart';

class LocalAuthService {
  // KEY PENYIMPANAN
  static const String _nameKey = 'user_name';
  static const String _emailKey = 'user_email';
  static const String _passwordKey = 'user_password';
  static const String _loggedInKey = 'is_logged_in';

  // REGISTER
  static Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // Cek apakah email sudah terdaftar
    final savedEmail = prefs.getString(_emailKey);

    if (savedEmail == email.trim()) {
      return false;
    }

    await prefs.setString(_nameKey, name.trim());
    await prefs.setString(_emailKey, email.trim());
    await prefs.setString(_passwordKey, password);
    await prefs.setBool(_loggedInKey, true);

    return true;
  }

  // LOGIN
  static Future<bool> login({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final savedEmail = prefs.getString(_emailKey);
    final savedPassword = prefs.getString(_passwordKey);

    if (savedEmail == email.trim() &&
        savedPassword == password) {
      await prefs.setBool(_loggedInKey, true);
      return true;
    }

    return false;
  }

  // MENGAMBIL DATA PENGGUNA YANG SEDANG LOGIN
  static Future<Map<String, String>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();

    final isLoggedIn = prefs.getBool(_loggedInKey) ?? false;

    if (!isLoggedIn) {
      return null;
    }

    final name = prefs.getString(_nameKey);
    final email = prefs.getString(_emailKey);

    if (name == null || email == null) {
      return null;
    }

    return {
      'name': name,
      'email': email,
    };
  }

  // MEMPERBARUI PROFIL
  static Future<bool> updateProfile({
    required String name,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_nameKey, name.trim());
    await prefs.setString(_emailKey, email.trim());

    return true;
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_loggedInKey, false);
  }

  // CEK STATUS LOGIN
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(_loggedInKey) ?? false;
  }
}
