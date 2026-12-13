import 'package:flutter/material.dart';
import 'package:user_eqraa/pages/onboarding_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
@override
void initState() {
    super.initState();
    startApp();
  }

  Future<void> startApp() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const OnboardingPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  Color(0xff245C4A),
      body: SafeArea(
        child: Center(
          child: Column(
            children: [
               Spacer(flex: 3),
              Container(
                width: 150,
                height: 150,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Image.asset('assets/images/Logo.png', fit: BoxFit.cover),
              ),
               SizedBox(height: 20),
               Text(
                'Eqraa · إقـرأ',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
               SizedBox(height: 10),
               Text(
                textAlign: TextAlign.center,
                'Your digital library for borrowing books with ease',
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
               Spacer(flex: 4),
              SizedBox(
                width: 110,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child:  LinearProgressIndicator(
                    minHeight: 4,
                    color: Colors.white,
                    backgroundColor: Colors.white24,
                  ),
                ),
              ),
               SizedBox(height: 10),
               Text(
                'The library is being prepared...',
                style: TextStyle(fontSize: 12, color: Colors.white),
              ),
               SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
