import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/l10n/app_strings.dart';

class SettingsStorage {
  SettingsStorage(this._prefs);

  static const String _keyLanguage = 'app_language';
  static const String _keyThemeMode = 'app_theme_mode';

  final SharedPreferences _prefs;

  AppLanguage getLanguage() {
    return AppLanguage.fromCode(_prefs.getString(_keyLanguage));
  }

  Future<void> setLanguage(AppLanguage language) async {
    await _prefs.setString(_keyLanguage, language.code);
  }

  ThemeMode getThemeMode() {
    final raw = _prefs.getString(_keyThemeMode);
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(_keyThemeMode, raw);
  }
}
