import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AiVoiceType {
  boy(
    id: 'boy',
    label: "Boy's Voice",
    pitch: 1.45,
    speechRate: 0.54,
    prefersMale: true,
  ),
  adultMale(
    id: 'adult_male',
    label: 'Adult Male Voice',
    pitch: 0.72,
    speechRate: 0.47,
    prefersMale: true,
  ),
  girl(
    id: 'girl',
    label: "Girl's Voice",
    pitch: 1.65,
    speechRate: 0.55,
    prefersMale: false,
  ),
  adultFemale(
    id: 'adult_female',
    label: 'Adult Female Voice',
    pitch: 1.12,
    speechRate: 0.50,
    prefersMale: false,
  );

  final String id;
  final String label;
  final double pitch;
  final double speechRate;
  final bool prefersMale;

  const AiVoiceType({
    required this.id,
    required this.label,
    required this.pitch,
    required this.speechRate,
    required this.prefersMale,
  });

  static AiVoiceType fromId(String? value) {
    for (final item in AiVoiceType.values) {
      if (item.id == value) return item;
    }
    return AiVoiceType.boy;
  }
}

class VoiceSettings {
  final bool listenMode;
  final AiVoiceType selectedVoice;

  const VoiceSettings({
    this.listenMode = true,
    this.selectedVoice = AiVoiceType.boy,
  });

  VoiceSettings copyWith({
    bool? listenMode,
    AiVoiceType? selectedVoice,
  }) {
    return VoiceSettings(
      listenMode: listenMode ?? this.listenMode,
      selectedVoice: selectedVoice ?? this.selectedVoice,
    );
  }
}

class VoiceSettingsService {
  static const String _listenModeKey = 'voice_listen_mode';
  static const String _selectedVoiceKey = 'voice_selected_ai_voice';

  static final ValueNotifier<VoiceSettings> notifier =
      ValueNotifier<VoiceSettings>(const VoiceSettings());

  static bool _loaded = false;

  /// Muat preferensi Listen Mode dan suara AI dari SharedPreferences.
  static Future<VoiceSettings> load({bool forceRefresh = false}) async {
    if (_loaded && !forceRefresh) {
      return notifier.value;
    }

    final prefs = await SharedPreferences.getInstance();
    final listenMode = prefs.getBool(_listenModeKey) ?? true;
    final voiceId = prefs.getString(_selectedVoiceKey);
    final settings = VoiceSettings(
      listenMode: listenMode,
      selectedVoice: AiVoiceType.fromId(voiceId),
    );
    notifier.value = settings;
    _loaded = true;
    return settings;
  }

  /// Simpan status Listen Mode (true/false).
  static Future<VoiceSettings> setListenMode(bool enabled) async {
    final current = await load();
    final updated = current.copyWith(listenMode: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_listenModeKey, enabled);
    notifier.value = updated;
    return updated;
  }

  /// Pilih satu suara AI aktif (eksklusif).
  static Future<VoiceSettings> setSelectedVoice(AiVoiceType voice) async {
    final current = await load();
    final updated = current.copyWith(selectedVoice: voice);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedVoiceKey, voice.id);
    notifier.value = updated;
    return updated;
  }

  /// Terapkan profil suara atau mode bisu ke instance FlutterTts.
  static Future<VoiceSettings> applyToTts(FlutterTts tts) async {
    final settings = await load(forceRefresh: true);

    if (!settings.listenMode) {
      await tts.stop();
      await tts.setVolume(0.0);
      return settings;
    }

    final voice = settings.selectedVoice;
    await tts.setVolume(1.0);

    String targetLocale = 'id-ID';
    try {
      final isIdAvailable = await tts.isLanguageAvailable('id-ID');
      if (isIdAvailable != true && isIdAvailable != 1) {
        targetLocale = 'en-US';
      }
      await tts.setLanguage(targetLocale);
    } catch (_) {}

    await _applyMatchingDeviceVoice(tts, voice, targetLocale);
    await tts.setPitch(voice.pitch);
    await tts.setSpeechRate(voice.speechRate);

    return settings;
  }

  static Future<void> _applyMatchingDeviceVoice(
    FlutterTts tts,
    AiVoiceType voice,
    String targetLocale,
  ) async {
    try {
      final rawVoices = await tts.getVoices;
      if (rawVoices is! List || rawVoices.isEmpty) return;

      final localePrefix = targetLocale.split('-').first.toLowerCase();
      final candidates = rawVoices
          .whereType<Map>()
          .map((m) => m.map((k, v) => MapEntry(k.toString(), v?.toString() ?? '')))
          .where((m) {
            final loc = (m['locale'] ?? '').toLowerCase();
            final name = (m['name'] ?? '').toLowerCase();
            return (loc.startsWith(localePrefix) || name.startsWith(localePrefix)) &&
                (m['name']?.isNotEmpty ?? false);
          })
          .toList();

      if (candidates.isEmpty) return;

      candidates.sort((a, b) => (a['name'] ?? '').compareTo(b['name'] ?? ''));

      // Cari voice yang cocok dengan gender bila metadata tersedia.
      final genderKey = voice.prefersMale ? 'male' : 'female';
      Map<String, String>? matched;
      for (final candidate in candidates) {
        final gender = (candidate['gender'] ?? '').toLowerCase();
        final name = (candidate['name'] ?? '').toLowerCase();
        if (gender == genderKey ||
            (voice.prefersMale &&
                (name.contains('male') || name.contains('-ide-') || name.contains('-dfz-'))) ||
            (!voice.prefersMale &&
                (name.contains('female') || name.contains('-idc-')))) {
          matched = candidate;
          break;
        }
      }

      // Jika device punya beberapa voice lokal tanpa tag gender, petakan stabil per indeks.
      matched ??= candidates[voice.index % candidates.length];

      final voiceName = matched['name'];
      final voiceLocale = matched['locale'];
      if (voiceName != null &&
          voiceName.isNotEmpty &&
          voiceLocale != null &&
          voiceLocale.isNotEmpty) {
        await tts.setVoice({'name': voiceName, 'locale': voiceLocale});
      }
    } catch (e) {
      debugPrint('Voice selection fallback to pitch/rate only: $e');
    }
  }
}
