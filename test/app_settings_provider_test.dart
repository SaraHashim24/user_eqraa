import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/providers/app_settings_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reminders persist between provider instances', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final settings = AppSettingsProvider(preferences);

    await settings.setReturnReminders(false);

    final restored = AppSettingsProvider(preferences);
    expect(restored.returnReminders, isFalse);
  });
}
