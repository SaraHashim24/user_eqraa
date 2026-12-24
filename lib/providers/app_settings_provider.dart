import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsProvider extends ChangeNotifier {
  AppSettingsProvider(this._preferences)
    : _themeMode = _preferences.getBool(_darkThemeKey) ?? false
          ? ThemeMode.dark
          : ThemeMode.light,
      _returnReminders = _preferences.getBool(_returnRemindersKey) ?? true;

  static const _darkThemeKey = 'dark_theme';
  static const _returnRemindersKey = 'return_reminders';

  final SharedPreferences _preferences;
  ThemeMode _themeMode;
  bool _returnReminders;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get returnReminders => _returnReminders;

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
