import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'localization_service.dart';

class VoiceEngine {
  static const double _defaultSpeechRate = 0.4;
  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;
  String _currentLocale;

  VoiceEngine({String initialLocale = 'en-GB'})
      : _currentLocale = initialLocale {
    _init();
  }

  String get currentLocale => _currentLocale;
  String get _currentLangCode => _currentLocale.split('-').first.toLowerCase();

  Future<void> _init() async {
    if (_isInitialized) return;
    try {
      debugPrint('🎨 VoiceEngine: Initializing sensory-friendly voice...');

      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      await _tts.setSpeechRate(_defaultSpeechRate);

      await _applyLocale(_currentLocale);

      if (Platform.isIOS) {
        await _tts.setIosAudioCategory(IosTextToSpeechAudioCategory.playback, [
          IosTextToSpeechAudioCategoryOptions.allowBluetooth,
          IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
          IosTextToSpeechAudioCategoryOptions.mixWithOthers,
        ]);
      }

      await _tts.awaitSpeakCompletion(true);

      _tts.setErrorHandler((msg) {
        debugPrint('❌ VoiceEngine Error: $msg');
      });

      _isInitialized = true;
      debugPrint('✅ VoiceEngine: Ready ($_currentLocale).');
    } catch (e) {
      debugPrint('❌ VoiceEngine Init Error: $e');
    }
  }

  Future<void> _applyLocale(String targetLocale) async {
    if (!(Platform.isAndroid || Platform.isIOS)) {
      await _tts.setLanguage(targetLocale);
      return;
    }

    final rawLanguages = await _tts.getLanguages;
    final languages = (rawLanguages as List?)?.map((e) => e.toString()).toList() ?? [];
    final baseLang = targetLocale.split('-').first.toLowerCase();

    String? matchedLocale;
    if (languages.contains(targetLocale)) {
      matchedLocale = targetLocale;
    } else {
      for (final lang in languages) {
        if (lang.toLowerCase().startsWith(baseLang)) {
          matchedLocale = lang;
          break;
        }
      }
    }

    final resolved = matchedLocale ?? (targetLocale == 'en-GB' ? 'en-US' : targetLocale);
    await _tts.setLanguage(resolved);

    try {
      final rawVoices = await _tts.getVoices;
      final voices = (rawVoices as List?)?.cast<Map>() ?? [];
      final femaleVoice = voices.firstWhere(
        (v) =>
            v['locale'].toString().toLowerCase().startsWith(baseLang) &&
            (v['name'].toString().toLowerCase().contains('female') ||
                v['name'].toString().toLowerCase().contains('fis')),
        orElse: () => voices.firstWhere(
          (v) => v['locale'].toString().toLowerCase() == resolved.toLowerCase(),
          orElse: () => voices.firstWhere(
            (v) => v['locale'].toString().toLowerCase().startsWith(baseLang),
          ),
        ),
      );
      await _tts.setVoice({
        'name': femaleVoice['name'],
        'locale': femaleVoice['locale'],
      });
    } catch (_) {
      debugPrint('🎨 VoiceEngine: Using default voice for $resolved');
    }
  }

  /// Switches the active TTS language on the fly.
  Future<void> setLanguage(String locale) async {
    _currentLocale = locale;
    if (!_isInitialized) {
      await _init();
      return;
    }
    try {
      await _tts.stop();
      await _applyLocale(locale);
      debugPrint('🌐 VoiceEngine: Language switched to $locale');
    } catch (e) {
      debugPrint('❌ VoiceEngine setLanguage Error: $e');
    }
  }

  /// Returns true if the device TTS engine reports support for [locale] or its base language.
  Future<bool> isLanguageAvailable(String locale) async {
    if (!(Platform.isAndroid || Platform.isIOS)) return true;
    try {
      final rawLanguages = await _tts.getLanguages;
      final languages = (rawLanguages as List?)?.map((e) => e.toString().toLowerCase()).toList() ?? [];
      final base = locale.split('-').first.toLowerCase();
      return languages.any((l) => l == locale.toLowerCase() || l.startsWith(base));
    } catch (_) {
      return true;
    }
  }

  Future<void> speakMastery(String itemName, {String? childName}) async {
    if (!_isInitialized) await _init();

    debugPrint('🎤 VoiceEngine: Speaking mastery for $itemName');
    await _tts.stop();

    final message = LocalizationService.instance.phrase(
      'congrats_learned',
      _currentLangCode,
      params: {'item': itemName},
      fallback: 'Congratulations! You have learned $itemName!',
    );
    final result = await _tts.speak(message);
    if (result == 0) {
      debugPrint('⚠️ VoiceEngine: Speak returned 0 (failed or interrupted)');
    }
  }

  Future<void> speak(
    String text, {
    double? pitch,
    double? rate,
    double? volume,
  }) async {
    if (!_isInitialized) await _init();
    await _tts.stop();

    try {
      if (volume != null) await _tts.setVolume(volume.clamp(0.0, 1.0));
      if (pitch != null) await _tts.setPitch(pitch);
      if (rate != null) await _tts.setSpeechRate(rate);

      await _tts.speak(text);
    } finally {
      if (volume != null) await _tts.setVolume(1.0);
      if (pitch != null) await _tts.setPitch(1.0);
      if (rate != null) await _tts.setSpeechRate(_defaultSpeechRate);
    }
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
