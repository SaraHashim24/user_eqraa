import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsProvider extends ChangeNotifier {
  AppSettingsProvider(this._preferences)
    : _returnReminders = _preferences.getBool(_returnRemindersKey) ?? true;

  static const _returnRemindersKey = 'return_reminders';

  final SharedPreferences _preferences;
  bool _returnReminders;

  bool get returnReminders => _returnReminders;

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
