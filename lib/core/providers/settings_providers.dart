import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

final settingsBoxProvider = Provider<Box>((ref) {
  return Hive.box('settings');
});

// Theme Mode Provider
final themeModeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((
  ref,
) {
  final box = ref.watch(settingsBoxProvider);
  return ThemeNotifier(box);
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  final Box _box;

  ThemeNotifier(this._box) : super(_loadThemeMode(_box));

  static ThemeMode _loadThemeMode(Box box) {
    final themeIndex = box.get('themeMode', defaultValue: 0);
    return ThemeMode.values[themeIndex];
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
    _box.put('themeMode', mode.index);
  }
}

// Language Provider
final languageProvider = StateNotifierProvider<LanguageNotifier, String>((ref) {
  final box = ref.watch(settingsBoxProvider);
  return LanguageNotifier(box);
});

class LanguageNotifier extends StateNotifier<String> {
  final Box _box;

  LanguageNotifier(this._box) : super(_loadLanguage(_box));

  static String _loadLanguage(Box box) {
    return box.get('language', defaultValue: 'fr');
  }

  void setLanguage(String langCode) {
    state = langCode;
    _box.put('language', langCode);
  }
}
