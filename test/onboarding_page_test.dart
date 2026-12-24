import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/core/resources/app_theme.dart';
import 'package:user_eqraa/pages/create_account_page.dart';
import 'package:user_eqraa/pages/onboarding_page.dart';
import 'package:user_eqraa/providers/app_settings_provider.dart';
import 'package:user_eqraa/providers/auth_provider.dart';

import 'helpers/localized_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Arabic onboarding opens the registration form without errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await initializeTestLocalization();

    await tester.pumpWidget(
      localizedTestApp(
        home: const OnboardingPage(),
        locale: const Locale('ar'),
        theme: AppTheme.light,
        providers: [
          ChangeNotifierProvider(
            create: (_) => AppSettingsProvider(preferences),
          ),
          ChangeNotifierProvider(create: (_) => AuthProvider(preferences)),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('استعر كتبك المفضلة في خطوات بسيطة'), findsOneWidget);
    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();

    expect(find.byType(CreateAccountPage), findsOneWidget);
    expect(find.text('أنشئ حسابك'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
