import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/core/app_theme.dart';
import 'package:user_eqraa/pages/profile_page.dart';
import 'package:user_eqraa/providers/app_settings_provider.dart';
import 'package:user_eqraa/providers/auth_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('editing local profile details persists name and phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final auth = AuthProvider(preferences);
    await auth.register(
      name: 'Sara',
      phone: '0912345678',
      password: 'demo-password',
      address: 'Old address',
    );

    await _pumpProfilePage(
      tester: tester,
      preferences: preferences,
      auth: auth,
      locale: const Locale('en'),
    );

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Sara Hashim');
    await tester.enterText(find.byType(TextFormField).at(1), '0998765432');
    await tester.enterText(find.byType(TextFormField).at(2), 'Updated address');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(auth.user?.name, 'Sara Hashim');
    expect(auth.user?.phone, '0998765432');
    expect(auth.user?.address, 'Updated address');
    final restored = AuthProvider(preferences);
    expect(restored.user?.name, 'Sara Hashim');
    expect(restored.user?.phone, '0998765432');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic language row aligns correctly on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final auth = AuthProvider(preferences);
    await auth.register(
      name: 'Sara',
      phone: '0912345678',
      password: 'demo-password',
      address: 'Damascus',
    );

    await _pumpProfilePage(
      tester: tester,
      preferences: preferences,
      auth: auth,
      locale: const Locale('ar'),
    );

    final languageLabel = tester.getRect(find.text('لغة التطبيق'));
    final languageIcon = tester.getRect(find.byIcon(Icons.translate));
    expect(languageIcon.center.dx, greaterThan(languageLabel.center.dx));
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpProfilePage({
  required WidgetTester tester,
  required SharedPreferences preferences,
  required AuthProvider auth,
  required Locale locale,
}) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppSettingsProvider(preferences)),
        ChangeNotifierProvider.value(value: auth),
      ],
      child: MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light,
        home: const ProfilePage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
