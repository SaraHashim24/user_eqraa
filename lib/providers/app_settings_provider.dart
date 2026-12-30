import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/core/constants/app_keys.dart';

class AppSettingsProvider extends ChangeNotifier {
  AppSettingsProvider(this._preferences)
    : _returnReminders =
          _preferences.getBool(AppKeys.returnRemindersKey) ?? true;

  final SharedPreferences _preferences;
  bool _returnReminders;

  bool get returnReminders => _returnReminders;

  Future<void> setReturnReminders(bool enabled) async {
    final previous = _returnReminders;
    _returnReminders = enabled;
    notifyListeners();
    try {
      if (!await _preferences.setBool(AppKeys.returnRemindersKey, enabled)) {
        throw StateError('Failed to persist the reminder setting.');
      }
    } catch (_) {
      _returnReminders = previous;
      notifyListeners();
      rethrow;
    }
  }
}
