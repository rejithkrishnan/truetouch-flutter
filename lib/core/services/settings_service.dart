import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  final SharedPreferences _prefs;

  SettingsService(this._prefs);

  static const _keySound = 'app_sound_enabled';
  static const _keyMusic = 'app_music_enabled';
  static const _keyVibration = 'app_vibration_enabled';
  static const _keyCardsPerPage = 'board_book_cards_per_page';
  static const _keyDisabledCategories = 'board_book_disabled_categories';
  static const _keyShuffleObjects = 'board_book_shuffle_objects';
  static const _keyRejectedItemIds = 'content_rejected_item_ids';
  static const _keyItemAgeOverrides = 'content_item_age_overrides';

  static const _keyVoiceVolume = 'app_voice_volume';
  static const _keyMusicVolume = 'app_music_volume';
  static const _keyChildName = 'app_child_name';
  static const _keyChildAge = 'app_child_age';
  static const _keyHasCompletedOnboarding = 'app_has_completed_onboarding';
  static const _keyScreenTimeLimit = 'app_screen_time_limit';
  static const _keyMinutesUsedToday = 'app_minutes_used_today';
  static const _keyLastUsageDate = 'app_last_usage_date';
  static const _keyAppLanguage = 'app_language_code';
  
  // -- Bubble Pop Settings --
  static const _keyBubblePopShowLetters = 'bubble_pop_show_letters';
  static const _keyBubblePopShowNumbers = 'bubble_pop_show_numbers';
  static const _keyBubblePopMaxBubbles = 'bubble_pop_max_bubbles';
  static const _keyBubblePopSpeed = 'bubble_pop_speed';
  static const _keyBubblePopInOrder = 'bubble_pop_in_order';
  static const _keyBubblePopMaxNumber = 'bubble_pop_max_number';

  // -- Starry Sky Settings --
  static const _keyStarrySkyMaxShapes = 'starry_sky_max_shapes';
  static const _keyStarrySkySpeed = 'starry_sky_speed';
  static const _keyStarrySkyInOrder = 'starry_sky_in_order';
  static const _keyStarrySkySpeakColor = 'starry_sky_speak_color';

  bool get isSoundEnabled => _prefs.getBool(_keySound) ?? true;
  Future<bool> setSoundEnabled(bool value) => _prefs.setBool(_keySound, value);

  bool get isMusicEnabled => _prefs.getBool(_keyMusic) ?? true;
  Future<bool> setMusicEnabled(bool value) => _prefs.setBool(_keyMusic, value);

  bool get isVibrationEnabled => _prefs.getBool(_keyVibration) ?? true;
  Future<bool> setVibrationEnabled(bool value) => _prefs.setBool(_keyVibration, value);

  int get cardsPerPage => _prefs.getInt(_keyCardsPerPage) ?? 1;
  Future<bool> setCardsPerPage(int value) => _prefs.setInt(_keyCardsPerPage, value);

  List<String> get disabledCategories => _prefs.getStringList(_keyDisabledCategories) ?? [];
  Future<bool> setDisabledCategories(List<String> categories) => 
      _prefs.setStringList(_keyDisabledCategories, categories);

  // -- Phase 2 Features --

  double get voiceVolume => _prefs.getDouble(_keyVoiceVolume) ?? 0.8;
  Future<bool> setVoiceVolume(double value) => _prefs.setDouble(_keyVoiceVolume, value);

  double get musicVolume => _prefs.getDouble(_keyMusicVolume) ?? 0.3;
  Future<bool> setMusicVolume(double value) => _prefs.setDouble(_keyMusicVolume, value);

  String get childName => _prefs.getString(_keyChildName) ?? '';
  Future<bool> setChildName(String value) => _prefs.setString(_keyChildName, value);

  int get childAge => _prefs.getInt(_keyChildAge) ?? 2;
  Future<bool> setChildAge(int value) => _prefs.setInt(_keyChildAge, value);

  bool get hasCompletedOnboarding => _prefs.getBool(_keyHasCompletedOnboarding) ?? false;
  Future<bool> setHasCompletedOnboarding(bool value) => _prefs.setBool(_keyHasCompletedOnboarding, value);

  int get screenTimeLimitMinutes => _prefs.getInt(_keyScreenTimeLimit) ?? 0;
  Future<bool> setScreenTimeLimitMinutes(int value) => _prefs.setInt(_keyScreenTimeLimit, value);

  int get minutesUsedToday => _prefs.getInt(_keyMinutesUsedToday) ?? 0;
  Future<bool> setMinutesUsedToday(int value) => _prefs.setInt(_keyMinutesUsedToday, value);

  String get lastUsageDate => _prefs.getString(_keyLastUsageDate) ?? '';
  Future<bool> setLastUsageDate(String value) => _prefs.setString(_keyLastUsageDate, value);

  String get appLanguageCode => _prefs.getString(_keyAppLanguage) ?? 'en';
  Future<bool> setAppLanguageCode(String code) => _prefs.setString(_keyAppLanguage, code);

  // -- Bubble Pop Features --

  bool get bubblePopShowLetters => _prefs.getBool(_keyBubblePopShowLetters) ?? true;
  Future<bool> setBubblePopShowLetters(bool value) => _prefs.setBool(_keyBubblePopShowLetters, value);

  bool get bubblePopShowNumbers => _prefs.getBool(_keyBubblePopShowNumbers) ?? true;
  Future<bool> setBubblePopShowNumbers(bool value) => _prefs.setBool(_keyBubblePopShowNumbers, value);

  int get bubblePopMaxBubbles => _prefs.getInt(_keyBubblePopMaxBubbles) ?? 5;
  Future<bool> setBubblePopMaxBubbles(int value) => _prefs.setInt(_keyBubblePopMaxBubbles, value);

  double get bubblePopSpeed => _prefs.getDouble(_keyBubblePopSpeed) ?? 1.0;
  Future<bool> setBubblePopSpeed(double value) => _prefs.setDouble(_keyBubblePopSpeed, value);

  bool get bubblePopInOrder => _prefs.getBool(_keyBubblePopInOrder) ?? false;
  Future<bool> setBubblePopInOrder(bool value) => _prefs.setBool(_keyBubblePopInOrder, value);

  int get bubblePopMaxNumber => _prefs.getInt(_keyBubblePopMaxNumber) ?? 10;
  Future<bool> setBubblePopMaxNumber(int value) => _prefs.setInt(_keyBubblePopMaxNumber, value);

  // -- Starry Sky Features --

  int get starrySkyMaxShapes => _prefs.getInt(_keyStarrySkyMaxShapes) ?? 5;
  Future<bool> setStarrySkyMaxShapes(int value) => _prefs.setInt(_keyStarrySkyMaxShapes, value);

  double get starrySkySpeed => _prefs.getDouble(_keyStarrySkySpeed) ?? 1.0;
  Future<bool> setStarrySkySpeed(double value) => _prefs.setDouble(_keyStarrySkySpeed, value);

  bool get starrySkyInOrder => _prefs.getBool(_keyStarrySkyInOrder) ?? false;
  Future<bool> setStarrySkyInOrder(bool value) => _prefs.setBool(_keyStarrySkyInOrder, value);

  bool get starrySkySpeakColor => _prefs.getBool(_keyStarrySkySpeakColor) ?? false;
  Future<bool> setStarrySkySpeakColor(bool value) => _prefs.setBool(_keyStarrySkySpeakColor, value);

  // -- Board Book Object Randomization --

  bool get isShuffleObjectsEnabled => _prefs.getBool(_keyShuffleObjects) ?? false;
  Future<bool> setShuffleObjectsEnabled(bool value) => _prefs.setBool(_keyShuffleObjects, value);

  // -- Content Item Moderation (Parent Mode) --

  List<String> get rejectedItemIds => _prefs.getStringList(_keyRejectedItemIds) ?? [];
  Future<bool> setRejectedItemIds(List<String> ids) => _prefs.setStringList(_keyRejectedItemIds, ids);

  bool isItemRejected(String itemId) => rejectedItemIds.contains(itemId);

  Future<void> setItemRejected(String itemId, bool isRejected) async {
    final list = List<String>.from(rejectedItemIds);
    if (isRejected) {
      if (!list.contains(itemId)) list.add(itemId);
    } else {
      list.remove(itemId);
    }
    await setRejectedItemIds(list);
  }

  Map<String, int> get itemAgeOverrides {
    final raw = _prefs.getString(_keyItemAgeOverrides);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, v as int));
    } catch (_) {
      return {};
    }
  }

  Future<bool> setItemAgeOverrides(Map<String, int> map) =>
      _prefs.setString(_keyItemAgeOverrides, jsonEncode(map));

  Future<void> setItemAge(String itemId, int age) async {
    final map = Map<String, int>.from(itemAgeOverrides);
    map[itemId] = age;
    await setItemAgeOverrides(map);
  }

  Future<void> resetItemAge(String itemId) async {
    final map = Map<String, int>.from(itemAgeOverrides);
    map.remove(itemId);
    await setItemAgeOverrides(map);
  }

  Future<void> resetAllItemCustomizations() async {
    await _prefs.remove(_keyRejectedItemIds);
    await _prefs.remove(_keyItemAgeOverrides);
  }
}

