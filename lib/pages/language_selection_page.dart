import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:user_eqraa/core/app_strings.dart';
import 'package:user_eqraa/core/app_theme.dart';
import 'package:user_eqraa/pages/home_page.dart';
import 'package:user_eqraa/pages/onboarding_page.dart';
import 'package:user_eqraa/providers/app_settings_provider.dart';
import 'package:user_eqraa/providers/auth_provider.dart';

class LanguageSelectionPage extends StatefulWidget {
  const LanguageSelectionPage({super.key});

  @override
  State<LanguageSelectionPage> createState() => _LanguageSelectionPageState();
}

class _LanguageSelectionPageState extends State<LanguageSelectionPage> {
  late String _selectedLanguage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = context.read<AppSettingsProvider>().locale.languageCode;
  }

  Future<void> _selectLanguage(String languageCode) async {
    if (_isSaving || _selectedLanguage == languageCode) return;
    final previousLanguage = _selectedLanguage;
    setState(() {
      _selectedLanguage = languageCode;
      _isSaving = true;
    });
    try {
      await context.read<AppSettingsProvider>().setLanguage(languageCode);
    } on StateError {
      if (!mounted) return;
      setState(() => _selectedLanguage = previousLanguage);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('settings_failed'))));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _continue() async {
    setState(() => _isSaving = true);
    try {
      await context.read<AppSettingsProvider>().setLanguage(_selectedLanguage);
      if (!mounted) return;
      final nextPage = context.read<AuthProvider>().isAuthenticated
          ? const HomePage()
          : const OnboardingPage();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => nextPage),
      );
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('settings_failed'))));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Spacer(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/images/logo.jpg',
                      width: 88,
                      height: 88,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    context.tr('choose_language'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('language_subtitle'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 32),
                  _languageOption(
                    languageCode: 'ar',
                    title: 'العربية',
                    subtitle: 'Arabic',
                  ),
                  const SizedBox(height: 12),
                  _languageOption(
                    languageCode: 'en',
                    title: 'English',
                    subtitle: 'English',
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      key: const ValueKey('continue-language'),
                      onPressed: _isSaving ? null : _continue,
                      child: _isSaving
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(context.tr('continue_app')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _languageOption({
    required String languageCode,
    required String title,
    required String subtitle,
  }) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = _selectedLanguage == languageCode;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: isSelected ? colors.primaryContainer : colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppTheme.primary : colors.outlineVariant,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('language-$languageCode'),
          borderRadius: BorderRadius.circular(16),
          onTap: _isSaving ? null : () => _selectLanguage(languageCode),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(subtitle),
            trailing: Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isSelected ? AppTheme.primary : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
