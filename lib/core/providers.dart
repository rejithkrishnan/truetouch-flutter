import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/module.dart';
import '../data/repositories/module_repository.dart';
import '../data/repositories/content_repository.dart';
import 'services/settings_service.dart';
import 'services/audio_service.dart';
import 'services/polyphonic_audio_pool.dart';
import 'services/haptic_service.dart';
import 'services/progress_service.dart';
import 'services/screen_time_service.dart';
import 'services/voice_engine.dart';
import 'services/localization_service.dart';
export 'routing/app_router.dart' show appRouterProvider;

// ---------- Repositories ----------

final moduleRepositoryProvider = Provider((ref) => ModuleRepository());
final contentRepositoryProvider = Provider((ref) => ContentRepository());

// ---------- Shared Preferences (must be overridden in main) ----------

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in ProviderScope');
});

// ---------- Services ----------

final settingsServiceProvider = Provider((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsService(prefs);
});

final audioServiceProvider = Provider<AudioService>((ref) {
  final settings = ref.watch(settingsServiceProvider);
  final voiceEngine = ref.watch(voiceEngineProvider);
  final service = AudioService(settings, voiceEngine);
  ref.onDispose(() => service.dispose());
  return service;
});

final polyphonicAudioPoolProvider = Provider<PolyphonicAudioPool>((ref) {
  final settings = ref.watch(settingsServiceProvider);
  final pool = PolyphonicAudioPool(settings);
  ref.onDispose(() => pool.dispose());
  return pool;
});

final hapticServiceProvider = Provider((ref) {
  final settings = ref.watch(settingsServiceProvider);
  return HapticService(settings);
});

final progressServiceProvider = Provider<ProgressService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ProgressService(prefs);
});

final screenTimeServiceProvider = ChangeNotifierProvider<ScreenTimeService>((ref) {
  final settings = ref.watch(settingsServiceProvider);
  return ScreenTimeService(settings);
});

final voiceEngineProvider = Provider<VoiceEngine>((ref) {
  final settings = ref.read(settingsServiceProvider);
  final initialLocale =
      LocalizationService.instance.languageByCode(settings.appLanguageCode).locale;
  final service = VoiceEngine(initialLocale: initialLocale);
  ref.onDispose(() => service.stop());
  return service;
});

final screenTimeLimitReachedProvider = Provider<bool>((ref) {
  final service = ref.watch(screenTimeServiceProvider);
  return service.isLimitReached;
});

// ---------- Global State ----------

final modulesProvider = FutureProvider<List<Module>>((ref) async {
  final repo = ref.watch(moduleRepositoryProvider);
  return repo.loadModules();
});

/// The child's configured age (1, 2, 3, 4, 5+). Used to filter age-appropriate content.
final childAgeProvider = StateProvider<int>((ref) {
  final settings = ref.watch(settingsServiceProvider);
  return settings.childAge;
});

/// Selected offline language code (e.g. 'en', 'es', 'fr', 'de', 'hi', 'ml').
final appLanguageProvider = StateProvider<String>((ref) {
  final settings = ref.watch(settingsServiceProvider);
  return settings.appLanguageCode;
});

/// A simple counter that increments whenever progress is recorded.
/// Used to trigger UI checks (like category completion celebrations).
final progressUpdateProvider = StateProvider<int>((ref) => 0);
