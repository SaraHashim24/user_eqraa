import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:user_eqraa/core/helpers/phone_utils.dart';
import 'package:user_eqraa/pages/create_account_page.dart';
import 'package:user_eqraa/pages/home_page.dart';
import 'package:user_eqraa/providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    this.initialDigits = '',
    this.initialDialCode = '+963',
  });

  final String initialDigits;
  final String initialDialCode;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final TextEditingController _phoneController;
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late String _dialCode;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _dialCode = widget.initialDialCode;
    _phoneController = TextEditingController(text: widget.initialDigits)
      ..addListener(_onInputChanged);
    _passwordController.addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onInputChanged() => setState(() {});

  String? _validatePhone(String? value) {
    final digits = (value ?? '').trim();
    if (digits.isEmpty) return 'phone_required'.tr();
    final valid = _dialCode == '+963'
        ? RegExp(r'^9\d{8}$').hasMatch(digits)
        : RegExp(r'^\d{7,12}$').hasMatch(digits);
    return valid ? null : 'phone_invalid'.tr();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final phone = phoneForApi(_dialCode, _phoneController.text);
    final success = await auth.login(
      phone: phone,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
        (_) => false,
      );
    } else {
      final errorMessage = auth.errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorMessage == AuthProvider.invalidCredentialsMessage
                ? 'credentials_invalid'.tr()
                : errorMessage ?? 'login_failed'.tr(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('login'.tr()),
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/images/logo.jpg',
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'welcome_back'.tr(),
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'login_subtitle'.tr(),
                style: TextStyle(color: colors.onSurfaceVariant, height: 1.5),
              ),
              const SizedBox(height: 10),
              Text(
                'offline_demo_note'.tr(),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.primary),
              ),
              const SizedBox(height: 28),
              _label(context, 'phone'.tr()),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: CountryCodePicker(
                        onChanged: (country) {
                          setState(
                            () => _dialCode = country.dialCode ?? '+963',
                          );
                        },
                        initialSelection: _countryForDialCode(_dialCode),
                        favorite: const ['SY', 'SA', 'AE', 'JO'],
                        dialogTextStyle: TextStyle(color: colors.onSurface),
                        searchDecoration: InputDecoration(
                          hintText: 'search_country'.tr(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textDirection: TextDirection.ltr,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        maxLength: 12,
                        decoration: InputDecoration(
                          hintText: 'phone_hint'.tr(),
                          counterText: '',
                        ),
                        validator: _validatePhone,
                        onFieldSubmitted: (_) =>
                            FocusScope.of(context).nextFocus(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _label(context, 'password'.tr()),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                maxLength: 64,
                decoration: InputDecoration(
                  hintText: 'password_hint'.tr(),
                  counterText: '',
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (value) =>
                    (value ?? '').isEmpty ? 'password_required'.tr() : null,
                onFieldSubmitted: (_) => _login(),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed:
                    !auth.isLoading &&
                        _phoneController.text.isNotEmpty &&
                        _passwordController.text.isNotEmpty
                    ? _login
                    : null,
                child: auth.isLoading
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text('login'.tr()),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'new_user'.tr(),
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreateAccountPage(),
                      ),
                    ),
                    child: Text('create_account_link'.tr()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(fontWeight: FontWeight.w600),
    ),
  );

  String _countryForDialCode(String dialCode) {
    const countryCodes = {
      '+963': 'SY',
      '+966': 'SA',
      '+971': 'AE',
      '+962': 'JO',
    };
    return countryCodes[dialCode] ?? 'SY';
  }
}
