import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/core/providers/theme_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads and toggles the saved theme', () async {
    SharedPreferences.setMockInitialValues({'dark_theme': true});
    final preferences = await SharedPreferences.getInstance();
    final theme = ThemeProvider(preferences)..loadTheme();

    expect(theme.isDarkTheme, isTrue);

    await theme.toggleTheme();
    expect(theme.isDarkTheme, isFalse);
    expect(preferences.getBool('dark_theme'), isFalse);

    final restored = ThemeProvider(preferences)..loadTheme();
    expect(restored.isDarkTheme, isFalse);
  });
}
