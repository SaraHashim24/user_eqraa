import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:provider/provider.dart';
import 'package:user_eqraa/core/resources/app_colors.dart';
import 'package:user_eqraa/pages/home_page.dart';
import 'package:user_eqraa/pages/onboarding_page.dart';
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
    _selectedLanguage = 'ar';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selectedLanguage = context.locale.languageCode;
  }

  Future<void> _selectLanguage(String languageCode) async {
    if (_isSaving || _selectedLanguage == languageCode) return;
    final previousLanguage = _selectedLanguage;
    setState(() {
      _selectedLanguage = languageCode;
      _isSaving = true;
    });
    try {
      await context.setLocale(Locale(languageCode));
    } on StateError {
      if (!mounted) return;
      setState(() => _selectedLanguage = previousLanguage);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('settings_failed'.tr())));
    } on ArgumentError {
      if (!mounted) return;
      setState(() => _selectedLanguage = previousLanguage);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('settings_failed'.tr())));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _continue() async {
    setState(() => _isSaving = true);
    try {
      await context.setLocale(Locale(_selectedLanguage));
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
          .showSnackBar(SnackBar(content: Text('settings_failed'.tr())));
    } on ArgumentError {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('settings_failed'.tr())));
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
                    'choose_language'.tr(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'language_subtitle'.tr(),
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
                          : Text('continue_app'.tr()),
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
          color: isSelected ? AppColors.primary : colors.outlineVariant,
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
              color: isSelected ? AppColors.primary : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
