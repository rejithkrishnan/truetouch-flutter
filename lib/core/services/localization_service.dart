import 'dart:convert';
import 'package:flutter/services.dart';

/// Metadata for an offline supported language and its TTS locale.
class AppLanguage {
  final String code;
  final String locale;
  final String name;
  final String nativeName;

  const AppLanguage({
    required this.code,
    required this.locale,
    required this.name,
    required this.nativeName,
  });

  factory AppLanguage.fromJson(Map<String, dynamic> json) {
    return AppLanguage(
      code: json['code'] as String,
      locale: json['locale'] as String,
      name: json['name'] as String,
      nativeName: json['nativeName'] as String,
    );
  }
}

/// Offline curated translation lookup for items, categories, and spoken phrases.
class LocalizationService {
  LocalizationService._();
  static final LocalizationService instance = LocalizationService._();

  static const List<AppLanguage> _defaultLanguages = [
    AppLanguage(code: 'en', locale: 'en-GB', name: 'English', nativeName: 'English'),
    AppLanguage(code: 'es', locale: 'es-ES', name: 'Spanish', nativeName: 'Español'),
    AppLanguage(code: 'fr', locale: 'fr-FR', name: 'French', nativeName: 'Français'),
    AppLanguage(code: 'de', locale: 'de-DE', name: 'German', nativeName: 'Deutsch'),
    AppLanguage(code: 'hi', locale: 'hi-IN', name: 'Hindi', nativeName: 'हिन्दी'),
    AppLanguage(code: 'ml', locale: 'ml-IN', name: 'Malayalam', nativeName: 'മലയാളം'),
  ];

  bool _loaded = false;
  List<AppLanguage> _languages = _defaultLanguages;
  Map<String, Map<String, String>> _items = {};
  Map<String, Map<String, String>> _categories = {};
  Map<String, Map<String, String>> _phrases = {};
  Map<String, Map<String, String>> _shapes = {};
  Map<String, Map<String, String>> _colors = {};

  /// Loads curated offline translations from `assets/data/translations.json`.
  Future<void> load() async {
    if (_loaded) return;
    try {
      final raw = await rootBundle.loadString('assets/data/translations.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;

      final langs = decoded['languages'] as List<dynamic>? ?? [];
      if (langs.isNotEmpty) {
        _languages = langs
            .map((e) => AppLanguage.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      _items = _parseSection(decoded['items']);
      _categories = _parseSection(decoded['categories']);
      _phrases = _parseSection(decoded['phrases']);
      _shapes = _parseSection(decoded['shapes']);
      _colors = _parseSection(decoded['colors']);
      _loaded = true;
    } catch (_) {
      // Falls back safely to default English labels (e.g. in minimal widget tests).
    }
  }

  Map<String, Map<String, String>> _parseSection(dynamic section) {
    if (section is! Map<String, dynamic>) return {};
    return section.map((key, value) {
      final map = (value as Map<String, dynamic>).map(
        (lang, text) => MapEntry(lang, text.toString()),
      );
      return MapEntry(key, map);
    });
  }

  List<AppLanguage> get languages => _languages;

  AppLanguage languageByCode(String code) {
    return _languages.firstWhere(
      (l) => l.code == code,
      orElse: () => _languages.first,
    );
  }

  /// Returns the localized display/spoken name for an item ID, falling back to [fallbackName].
  String itemName(String itemId, String fallbackName, String langCode) {
    if (langCode == 'en') return fallbackName;
    return _items[itemId]?[langCode] ?? fallbackName;
  }

  /// Returns the localized display/spoken name for a category ID, falling back to [fallbackName].
  String categoryName(String categoryId, String fallbackName, String langCode) {
    if (langCode == 'en') return fallbackName;
    return _categories[categoryId]?[langCode] ?? fallbackName;
  }

  /// Returns a localized phrase with optional `{key}` placeholder substitution.
  String phrase(
    String key,
    String langCode, {
    Map<String, String> params = const {},
    String fallback = '',
  }) {
    var text = _phrases[key]?[langCode] ?? _phrases[key]?['en'] ?? fallback;
    params.forEach((k, v) {
      text = text.replaceAll('{$k}', v);
    });
    return text;
  }

  /// Returns a localized shape name, falling back to [fallback].
  String shapeName(String shapeKey, String fallback, String langCode) {
    return _shapes[shapeKey]?[langCode] ?? _shapes[shapeKey]?['en'] ?? fallback;
  }

  /// Returns a localized color name, falling back to [fallback].
  String colorName(String colorKey, String fallback, String langCode) {
    return _colors[colorKey]?[langCode] ?? _colors[colorKey]?['en'] ?? fallback;
  }

  /// Returns localized "Color Shape" (or just "Shape" if [includeColor] is false).
  String shapeLabel(
    String colorKey,
    String colorFallback,
    String shapeKey,
    String shapeFallback,
    String langCode, {
    bool includeColor = true,
  }) {
    final shape = shapeName(shapeKey, shapeFallback, langCode);
    if (!includeColor) return shape;
    final color = colorName(colorKey, colorFallback, langCode);
    return '$color $shape';
  }
}
