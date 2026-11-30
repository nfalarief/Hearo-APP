import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ============================================================
// API SERVICE - Semua komunikasi ke backend Next.js
// Base URL: http://localhost:3000/api/v1
// ============================================================

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api/v1';

  // ---- KEY PENYIMPANAN TOKEN ----
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  // ============================================================
  // TOKEN HELPERS
  // ============================================================

  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }

  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }

  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, accessToken);
    await prefs.setString(_refreshTokenKey, refreshToken);
  }

  static Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.setBool('is_logged_in', false);
  }

  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // ---- HEADER HELPER ----
  static Future<Map<String, String>> _authHeaders() async {
    final token = await getAccessToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ============================================================
  // AUTH ENDPOINTS
  // ============================================================

  /// Login dengan username atau email
  static Future<ApiResult> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'usernameOrEmail': usernameOrEmail,
          'password': password,
        }),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        final data = body['data'];
        await saveTokens(
          accessToken: data['accessToken'],
          refreshToken: data['refreshToken'],
        );
        // Simpan juga is_logged_in untuk kompatibilitas
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', true);
        return ApiResult.success(data);
      }

      return ApiResult.error(body['message'] ?? 'Login gagal');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server. Pastikan backend berjalan.');
    }
  }

  /// Register akun baru
  static Future<ApiResult> register({
    required String usernameOrEmail,
    required String password,
  }) async {
    // Tentukan apakah input adalah email atau username
    final bool isEmail = usernameOrEmail.contains('@');
    final Map<String, dynamic> body = {
      'password': password,
      if (isEmail) 'email': usernameOrEmail,
      if (!isEmail) 'username': usernameOrEmail,
      'fullName': usernameOrEmail.split('@').first,
    };

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final resBody = jsonDecode(response.body);

      if (response.statusCode == 201 && resBody['success'] == true) {
        final data = resBody['data'];
        await saveTokens(
          accessToken: data['accessToken'],
          refreshToken: data['refreshToken'],
        );
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', true);
        return ApiResult.success(data);
      }

      return ApiResult.error(resBody['message'] ?? 'Registrasi gagal');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server. Pastikan backend berjalan.');
    }
  }

  /// Ambil data profil user yang sedang login
  static Future<ApiResult> getMe() async {
    try {
      final headers = await _authHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: headers,
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal mengambil profil');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  /// Logout
  static Future<void> logout() async {
    await clearTokens();
  }

  // ============================================================
  // PROFILE ENDPOINT
  // ============================================================

  /// Update profil (fullName, password baru, dll)
  static Future<ApiResult> updateProfile({
    String? fullName,
    String? currentPassword,
    String? newPassword,
  }) async {
    try {
      final headers = await _authHeaders();
      final Map<String, dynamic> body = {};
      if (fullName != null) body['fullName'] = fullName;
      if (currentPassword != null) body['currentPassword'] = currentPassword;
      if (newPassword != null) body['newPassword'] = newPassword;

      final response = await http.put(
        Uri.parse('$baseUrl/profile'),
        headers: headers,
        body: jsonEncode(body),
      );

      final resBody = jsonDecode(response.body);

      if (response.statusCode == 200 && resBody['success'] == true) {
        return ApiResult.success(resBody['data']);
      }

      return ApiResult.error(resBody['message'] ?? 'Gagal update profil');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  // ============================================================
  // LEARN ENDPOINTS
  // ============================================================

  /// Ambil semua level (Beginner, Intermediate, Advanced)
  static Future<ApiResult> getLevels() async {
    try {
      final headers = await _authHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/learn/levels'),
        headers: headers,
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal mengambil level');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  /// Ambil lessons berdasarkan levelCode: beginner / intermediate / advanced
  static Future<ApiResult> getLessons(String levelCode) async {
    try {
      final headers = await _authHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/learn/lessons?levelCode=$levelCode'),
        headers: headers,
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal mengambil lessons');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  /// Simpan progres belajar
  static Future<ApiResult> submitProgress(int lessonId) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/learn/progress'),
        headers: headers,
        body: jsonEncode({'lessonId': lessonId}),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal menyimpan progres');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  /// Submit jawaban kuis (Intermediate QUIZ_WORD / Advanced QUIZ_SPO)
  static Future<ApiResult> submitQuiz({
    required int lessonId,
    required String userAnswer,
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/learn/quiz/submit'),
        headers: headers,
        body: jsonEncode({
          'lessonId': lessonId,
          'userAnswer': userAnswer,
        }),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal submit kuis');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  // ============================================================
  // VOICE ENDPOINTS
  // ============================================================

  /// Ambil daftar quick phrases
  static Future<ApiResult> getQuickPhrases() async {
    try {
      final headers = await _authHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/voice/quick-phrases'),
        headers: headers,
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal mengambil frasa cepat');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  /// Tambah quick phrase baru
  static Future<ApiResult> addQuickPhrase(String phrase) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/voice/quick-phrases'),
        headers: headers,
        body: jsonEncode({'phrase': phrase}),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 201 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal menambah frasa');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  // ============================================================
  // GAMES ENDPOINTS
  // ============================================================

  /// Ambil daftar game
  static Future<ApiResult> getGames() async {
    try {
      final headers = await _authHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/games'),
        headers: headers,
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal mengambil games');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  /// Submit skor game
  static Future<ApiResult> submitScore({
    required String gameCode,
    required int score,
    double accuracy = 0,
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/games/score'),
        headers: headers,
        body: jsonEncode({
          'gameCode': gameCode,
          'score': score,
          'accuracy': accuracy,
        }),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal submit skor');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  // ============================================================
  // GESTURE ENDPOINTS
  // ============================================================

  /// Ambil daftar gestures
  static Future<ApiResult> getGestures() async {
    try {
      final headers = await _authHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/gestures'),
        headers: headers,
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal mengambil gestures');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  /// Tambah gesture baru
  static Future<ApiResult> addGesture({
    required String name,
    String? description,
    String? mediaUrl,
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/gestures'),
        headers: headers,
        body: jsonEncode({
          'name': name,
          if (description != null) 'description': description,
          if (mediaUrl != null) 'mediaUrl': mediaUrl,
        }),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 201 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal menambah gesture');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  // ============================================================
  // CHAT AI ENDPOINTS
  // ============================================================

  /// Kirim pesan ke AI
  static Future<ApiResult> sendChatMessage({
    required String message,
    String? sessionId,
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/chat'),
        headers: headers,
        body: jsonEncode({
          'message': message,
          if (sessionId != null) 'sessionId': sessionId,
        }),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal mengirim pesan');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  /// Ambil riwayat chat
  static Future<ApiResult> getChatHistory() async {
    try {
      final headers = await _authHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/chat'),
        headers: headers,
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal mengambil riwayat chat');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }
}

// ============================================================
// MODEL HASIL API
// ============================================================

class ApiResult {
  final bool success;
  final dynamic data;
  final String? errorMessage;

  ApiResult._({required this.success, this.data, this.errorMessage});

  factory ApiResult.success(dynamic data) =>
      ApiResult._(success: true, data: data);

  factory ApiResult.error(String message) =>
      ApiResult._(success: false, errorMessage: message);
}
