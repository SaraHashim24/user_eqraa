import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/core/providers/theme_provider.dart';
import 'package:user_eqraa/main.dart';
import 'package:user_eqraa/pages/language_selection_page.dart';
import 'package:user_eqraa/pages/onboarding_page.dart';
import 'package:user_eqraa/providers/app_settings_provider.dart';
import 'package:user_eqraa/providers/auth_provider.dart';

import 'helpers/localized_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('splash opens language selection and switches locale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await initializeTestLocalization();

    await tester.pumpWidget(
      withEasyLocalization(
        startLocale: const Locale('ar'),
        saveLocale: true,
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => AppSettingsProvider(preferences),
            ),
            ChangeNotifierProvider(
              create: (_) => ThemeProvider(preferences)..loadTheme(),
            ),
            ChangeNotifierProvider(create: (_) => AuthProvider(preferences)),
          ],
          child: const MyApp(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(find.byType(LanguageSelectionPage), findsOneWidget);
    expect(find.text('اختر لغة التطبيق'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('language-en')));
    await tester.pumpAndSettle();
    expect(find.text('Choose your language'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('continue-language')));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(
      find.text('Borrow your favorite books in a few simple steps'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
