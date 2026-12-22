import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/providers/app_settings_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'language, theme, and reminders persist between provider instances',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final settings = AppSettingsProvider(preferences);

      await settings.setLanguage('en');
      await settings.setDarkMode(true);
      await settings.setReturnReminders(false);

      final restored = AppSettingsProvider(preferences);
      expect(restored.locale, const Locale('en'));
      expect(restored.themeMode, ThemeMode.dark);
      expect(restored.returnReminders, isFalse);
    },
  );

  test('rejects unsupported language values', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = AppSettingsProvider(await SharedPreferences.getInstance());

    expect(() => settings.setLanguage('fr'), throwsArgumentError);
  });
}
