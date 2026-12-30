import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/core/providers/theme_provider.dart';
import 'package:user_eqraa/core/resources/app_theme.dart';
import 'package:user_eqraa/pages/splash_page.dart';
import 'package:user_eqraa/providers/app_settings_provider.dart';
import 'package:user_eqraa/providers/auth_provider.dart';
import 'package:user_eqraa/services/api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final savedLanguage = preferences.getString('app_language');
  final startLocale = savedLanguage == 'en'
      ? const Locale('en')
      : const Locale('ar');
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      fallbackLocale: const Locale('ar'),
      startLocale: startLocale,
      path: 'assets/i18n',
      saveLocale: true,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AppSettingsProvider(preferences),
          ),
          ChangeNotifierProvider(
            create: (_) => ThemeProvider(preferences)..loadTheme(),
          ),
          ChangeNotifierProvider(
            create: (_) => AuthProvider(
              preferences,
              apiService: ApiService(
                languageCode: () =>
                    preferences.getString('locale')?.split('_').first ??
                    startLocale.languageCode,
              ),
            ),
          ),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Eqraa',
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: context.localizationDelegates,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeProvider.isDarkTheme ? ThemeMode.dark : ThemeMode.light,
        home: const SplashPage(),
      ),
    );
  }
}
