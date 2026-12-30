import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/core/constants/app_keys.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._preferences);

  final SharedPreferences _preferences;
  bool _isDarkTheme = false;

  bool get isDarkTheme => _isDarkTheme;

  void loadTheme() {
    _isDarkTheme = _preferences.getBool(AppKeys.isDarkThemeKey) ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    final previous = _isDarkTheme;
    _isDarkTheme = !_isDarkTheme;
    notifyListeners();

    try {
      if (!await _preferences.setBool(AppKeys.isDarkThemeKey, _isDarkTheme)) {
        throw StateError('Failed to persist the theme mode.');
      }
    } catch (_) {
      _isDarkTheme = previous;
      notifyListeners();
      rethrow;
    }
  }
}
