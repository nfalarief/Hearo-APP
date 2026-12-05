import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ============================================================
// API SERVICE - Semua komunikasi ke backend Next.js
// Base URL: http://localhost:3000/api/v1
// (Untuk HP fisik via USB, jalankan: adb reverse tcp:3000 tcp:3000)
// ============================================================

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api/v1';
  // URL layanan AI BISINDO Flask (untuk HP fisik via USB, jalankan: adb reverse tcp:5000 tcp:5000)
  static const String aiBaseUrl = 'http://localhost:5000';
  // URL layanan MyChatBot FastAPI (untuk HP fisik via USB, jalankan: adb reverse tcp:8000 tcp:8000)
  static const String chatbotBaseUrl = 'http://localhost:8000';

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
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', true);
        return ApiResult.success(data);
      }

      return ApiResult.error(body['message'] ?? 'Login gagal');
    } catch (e) {
      return ApiResult.error(
        'Tidak dapat terhubung ke server. Pastikan backend berjalan.',
      );
    }
  }

  /// Register akun baru (backend mewajibkan email & username)
  static Future<ApiResult> register({
    required String usernameOrEmail,
    required String password,
  }) async {
    final bool isEmail = usernameOrEmail.contains('@');
    final String rawBase = isEmail
        ? usernameOrEmail.split('@').first
        : usernameOrEmail;

    // Bersihkan agar sesuai regex backend /^[a-zA-Z0-9_]+$/ (min 3, max 30)
    String cleanUsername = rawBase.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
    if (cleanUsername.length < 3) {
      cleanUsername = '${cleanUsername}user';
    }
    if (cleanUsername.length > 30) {
      cleanUsername = cleanUsername.substring(0, 30);
    }

    final String email = isEmail
        ? usernameOrEmail.trim()
        : '${cleanUsername.toLowerCase()}@hearo.app';

    final Map<String, dynamic> body = {
      'email': email,
      'username': cleanUsername,
      'password': password,
      'fullName': rawBase.length >= 2 ? rawBase : cleanUsername,
    };

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final resBody = jsonDecode(response.body);

      if ((response.statusCode == 201 || response.statusCode == 200) &&
          resBody['success'] == true) {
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
      return ApiResult.error(
        'Tidak dapat terhubung ke server. Pastikan backend berjalan.',
      );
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

  /// Update profil (fullName, email, password baru, bio)
  static Future<ApiResult> updateProfile({
    String? fullName,
    String? email,
    String? bio,
    String? currentPassword,
    String? newPassword,
  }) async {
    try {
      final headers = await _authHeaders();
      final Map<String, dynamic> body = {
        'fullName': ?fullName,
        'email': ?email,
        'bio': ?bio,
        'currentPassword': ?currentPassword,
        'newPassword': ?newPassword,
      };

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

  /// Simpan progres belajar (lessonId berupa String, misal "lesson-alphabet-A")
  static Future<ApiResult> submitProgress(
    String lessonId, {
    bool isCompleted = true,
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/learn/progress'),
        headers: headers,
        body: jsonEncode({
          'lessonId': lessonId,
          'isCompleted': isCompleted,
        }),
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

  /// Ambil statistik progres belajar
  static Future<ApiResult> getProgress() async {
    try {
      final headers = await _authHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/learn/progress'),
        headers: headers,
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        return ApiResult.success(body['data']);
      }

      return ApiResult.error(body['message'] ?? 'Gagal mengambil progres');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server.');
    }
  }

  /// Submit jawaban kuis (Intermediate QUIZ_WORD / Advanced QUIZ_SPO)
  static Future<ApiResult> submitQuiz({
    required String lessonId,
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
  static Future<ApiResult> addQuickPhrase(String phraseText) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/voice/quick-phrases'),
        headers: headers,
        body: jsonEncode({'phraseText': phraseText}),
      );

      final body = jsonDecode(response.body);

      if ((response.statusCode == 201 || response.statusCode == 200) &&
          body['success'] == true) {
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

  /// Ambil daftar game & leaderboard
  static Future<ApiResult> getGames({String? gameCode}) async {
    try {
      final headers = await _authHeaders();
      final url = gameCode != null
          ? '$baseUrl/games?gameCode=$gameCode'
          : '$baseUrl/games';
      final response = await http.get(
        Uri.parse(url),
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

  /// Submit skor game (gameCode: "mirror_practice" / "memory_practice")
  static Future<ApiResult> submitScore({
    required String gameCode,
    required int score,
    double accuracyPercentage = 0,
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/games/score'),
        headers: headers,
        body: jsonEncode({
          'gameCode': gameCode,
          'score': score,
          'accuracyPercentage': accuracyPercentage,
        }),
      );

      final body = jsonDecode(response.body);

      if ((response.statusCode == 201 || response.statusCode == 200) &&
          body['success'] == true) {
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

  /// Ambil daftar gestures user yang login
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

  /// Tambah gesture baru (backend mewajibkan gestureName & mediaUrl)
  static Future<ApiResult> addGesture({
    required String gestureName,
    String? description,
    String mediaUrl = 'assets/images/orang.png',
  }) async {
    try {
      final headers = await _authHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/gestures'),
        headers: headers,
        body: jsonEncode({
          'gestureName': gestureName,
          'description': ?description,
          'mediaUrl': mediaUrl.trim().isEmpty
              ? 'assets/images/orang.png'
              : mediaUrl.trim(),
        }),
      );

      final body = jsonDecode(response.body);

      if ((response.statusCode == 201 || response.statusCode == 200) &&
          body['success'] == true) {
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
          'sessionId': ?sessionId,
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
  static Future<ApiResult> getChatHistory({String? sessionId}) async {
    try {
      final headers = await _authHeaders();
      final url = sessionId != null
          ? '$baseUrl/chat?sessionId=$sessionId'
          : '$baseUrl/chat';
      final response = await http.get(
        Uri.parse(url),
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

  // ============================================================
  // 7. BISINDO AI DETECTION (Flask :5000)
  // ============================================================

  /// Kirim frame kamera (JPEG/PNG) ke bisindo-service POST /api/detect
  static Future<ApiResult> detectSign(List<int> imageBytes) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$aiBaseUrl/api/detect'),
      );
      request.files.add(
        http.MultipartFile.fromBytes(
          'frame',
          imageBytes,
          filename: 'frame.jpg',
        ),
      );

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 15),
      );
      final response = await http.Response.fromStream(streamedResponse);
      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResult.success(body);
      }

      return ApiResult.error(body['error'] ?? 'Gagal mendeteksi isyarat');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server AI BISINDO.');
    }
  }

  // ============================================================
  // 8. MYCHATBOT AI (FastAPI :8000)
  // ============================================================

  /// Kirim riwayat chat ke MyChatBot POST /api/chat
  static Future<ApiResult> sendChatbotMessage(
    List<Map<String, String>> messages,
  ) async {
    try {
      final trimmed = messages.length > 30
          ? messages.sublist(messages.length - 30)
          : messages;

      final response = await http
          .post(
            Uri.parse('$chatbotBaseUrl/api/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'messages': trimmed}),
          )
          .timeout(const Duration(seconds: 60));

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResult.success(body);
      }

      return ApiResult.error(body['detail'] ?? 'Gagal menghubungi MyChatBot');
    } catch (e) {
      return ApiResult.error('Tidak dapat terhubung ke server MyChatBot.');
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
