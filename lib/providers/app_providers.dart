import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/l10n/app_strings.dart';
import '../data/db/app_database.dart';
import '../data/preferences/settings_storage.dart';
import '../data/repositories/grocery_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope',
  );
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() {
    db.close();
  });
  return db;
});

final groceryRepositoryProvider = Provider<GroceryRepository>((ref) {
  return GroceryRepository(ref.watch(appDatabaseProvider));
});

final settingsStorageProvider = Provider<SettingsStorage>((ref) {
  return SettingsStorage(ref.watch(sharedPreferencesProvider));
});

class SettingsState {
  const SettingsState({required this.language, required this.themeMode});

  final AppLanguage language;
  final ThemeMode themeMode;

  SettingsState copyWith({AppLanguage? language, ThemeMode? themeMode}) {
    return SettingsState(
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    final storage = ref.watch(settingsStorageProvider);
    return SettingsState(
      language: storage.getLanguage(),
      themeMode: storage.getThemeMode(),
    );
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = state.copyWith(language: language);
    await ref.read(settingsStorageProvider).setLanguage(language);
  }

  Future<void> toggleLanguage() async {
    final next = state.language == AppLanguage.gu
        ? AppLanguage.en
        : AppLanguage.gu;
    await setLanguage(next);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(settingsStorageProvider).setThemeMode(mode);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);

final appStringsProvider = Provider<AppStrings>((ref) {
  final language = ref.watch(settingsProvider.select((s) => s.language));
  return AppStrings(language);
});
