import 'package:flutter/material.dart';
import 'package:user_eqraa/pages/splash_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('en'), 
      supportedLocales: const [Locale('en')],
      home: SplashPage(),
    );
  }
}
