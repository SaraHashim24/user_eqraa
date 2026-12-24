import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

const testLocales = [Locale('ar'), Locale('en')];

Map<String, Map<String, dynamic>>? _testTranslations;

Future<void> initializeTestLocalization() async {
  await EasyLocalization.ensureInitialized();
  if (_testTranslations != null) return;

  _testTranslations = {
    for (final locale in testLocales)
      locale.languageCode: jsonDecode(
        await rootBundle.loadString('assets/i18n/${locale.languageCode}.json'),
      ) as Map<String, dynamic>,
  };
}

class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) =>
      Future.value(_testTranslations![locale.languageCode]);
}

Widget withEasyLocalization({
  required Widget child,
  required Locale startLocale,
  bool saveLocale = false,
}) => EasyLocalization(
  supportedLocales: testLocales,
  fallbackLocale: const Locale('ar'),
  startLocale: startLocale,
  path: 'assets/i18n',
  assetLoader: const _TestAssetLoader(),
  saveLocale: saveLocale,
  child: child,
);

Widget localizedTestApp({
  required Widget home,
  required Locale locale,
  required ThemeData theme,
  required List<SingleChildWidget> providers,
}) => withEasyLocalization(
  startLocale: locale,
  child: MultiProvider(
    providers: providers,
    child: Builder(
      builder: (context) => MaterialApp(
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: context.localizationDelegates,
        theme: theme,
        home: home,
      ),
    ),
  ),
);
