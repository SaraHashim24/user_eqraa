import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/core/providers/theme_provider.dart';
import 'package:user_eqraa/core/resources/app_theme.dart';
import 'package:user_eqraa/pages/create_account_page.dart';
import 'package:user_eqraa/pages/login_page.dart';
import 'package:user_eqraa/pages/otp_page.dart';
import 'package:user_eqraa/providers/app_settings_provider.dart';
import 'package:user_eqraa/providers/auth_provider.dart';

import 'helpers/localized_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('login uses the account password without opening OTP', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await initializeTestLocalization();
    final auth = AuthProvider(preferences);
    await auth.register(
      name: 'Sara',
      phone: '0912345678',
      password: 'correct-password',
      address: 'Damascus',
    );
    await auth.logout();

    await tester.pumpWidget(
      _app(preferences, auth, const LoginPage(initialDigits: '912345678')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OtpPage), findsNothing);

    await tester.enterText(find.byType(TextFormField).at(1), 'wrong-password');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(auth.isAuthenticated, isFalse);
    expect(find.byType(OtpPage), findsNothing);

    await tester.enterText(
      find.byType(TextFormField).at(1),
      'correct-password',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(auth.isAuthenticated, isTrue);
    expect(auth.user?.name, 'Sara');
    expect(find.byType(OtpPage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('new account is not registered until OTP is verified', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await initializeTestLocalization();
    final auth = AuthProvider(preferences);

    await tester.pumpWidget(_app(preferences, auth, const CreateAccountPage()));
    await tester.pumpAndSettle();
    expect(find.byType(CreateAccountPage), findsOneWidget);
    expect(find.byType(TextFormField), findsWidgets);
    await tester.enterText(find.byType(TextFormField).at(0), 'Sara');
    await tester.enterText(find.byType(TextFormField).at(1), '912345678');
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'correct-password',
    );
    await tester.enterText(
      find.byType(TextFormField).at(3),
      'correct-password',
    );
    await tester.enterText(find.byType(TextFormField).at(4), 'Damascus');
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Create account'),
    );
    expect(
      tester
          .widgetList<TextFormField>(find.byType(TextFormField))
          .map((field) => field.controller?.text)
          .toList(),
      ['Sara', '912345678', 'correct-password', 'correct-password', 'Damascus'],
    );
    await tester.pump();
    final createButton = find.widgetWithText(ElevatedButton, 'Create account');
    expect(tester.widget<ElevatedButton>(createButton).onPressed, isNotNull);
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(find.byType(OtpPage), findsOneWidget);
    expect(auth.accountExists('0912345678'), isFalse);
    expect(auth.isAuthenticated, isFalse);

    final codeText = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data ?? '')
        .firstWhere((text) => text.startsWith('Demo code: '));
    final code = RegExp(r'\d{6}').firstMatch(codeText)!.group(0)!;
    await tester.enterText(find.byType(TextField), code);
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Verify'));
    await tester.pumpAndSettle();

    expect(auth.accountExists('0912345678'), isTrue);
    expect(
      auth.isAuthenticated,
      isTrue,
      reason:
          'error=${auth.errorMessage}, session=${preferences.getBool('local_demo_session')}',
    );
    expect(find.byType(OtpPage), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Widget _app(SharedPreferences preferences, AuthProvider auth, Widget home) =>
    localizedTestApp(
      home: home,
      locale: const Locale('en'),
      theme: AppTheme.light,
      providers: [
        ChangeNotifierProvider(create: (_) => AppSettingsProvider(preferences)),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(preferences)..loadTheme(),
        ),
        ChangeNotifierProvider.value(value: auth),
      ],
    );
