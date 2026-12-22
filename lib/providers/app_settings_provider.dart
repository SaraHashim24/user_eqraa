import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsProvider extends ChangeNotifier {
  AppSettingsProvider(this._preferences)
    : _locale = Locale(_preferences.getString(_languageKey) ?? 'ar'),
      _themeMode = _preferences.getBool(_darkThemeKey) ?? false
          ? ThemeMode.dark
          : ThemeMode.light,
      _returnReminders = _preferences.getBool(_returnRemindersKey) ?? true;

  static const _languageKey = 'app_language';
  static const _darkThemeKey = 'dark_theme';
  static const _returnRemindersKey = 'return_reminders';

  final SharedPreferences _preferences;
  Locale _locale;
  ThemeMode _themeMode;
  bool _returnReminders;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get returnReminders => _returnReminders;

  Future<void> setLanguage(String languageCode) async {
    if (languageCode != 'ar' && languageCode != 'en') {
      throw ArgumentError.value(languageCode, 'languageCode');
    }
    final previous = _locale;
    _locale = Locale(languageCode);
    notifyListeners();
    try {
      if (!await _preferences.setString(_languageKey, languageCode)) {
        throw StateError('Failed to persist the app language.');
      }
    } catch (_) {
      _locale = previous;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> setDarkMode(bool enabled) async {
    final previous = _themeMode;
    _themeMode = enabled ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    try {
      if (!await _preferences.setBool(_darkThemeKey, enabled)) {
        throw StateError('Failed to persist the theme mode.');
      }
    } catch (_) {
      _themeMode = previous;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> setReturnReminders(bool enabled) async {
    final previous = _returnReminders;
    _returnReminders = enabled;
    notifyListeners();
    try {
      if (!await _preferences.setBool(_returnRemindersKey, enabled)) {
        throw StateError('Failed to persist the reminder setting.');
      }
    } catch (_) {
      _returnReminders = previous;
      notifyListeners();
      rethrow;
    }
  }
}
