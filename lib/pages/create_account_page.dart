import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:user_eqraa/core/app_strings.dart';
import 'package:user_eqraa/core/phone_utils.dart';
import 'package:user_eqraa/pages/home_page.dart';
import 'package:user_eqraa/pages/login_page.dart';
import 'package:user_eqraa/providers/auth_provider.dart';

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _addressController = TextEditingController();
  String _dialCode = '+963';
  bool _obscurePassword = true;

  bool get _isPhoneValid {
    final digits = _phoneController.text.trim();
    if (_dialCode == '+963') return RegExp(r'^9\d{8}$').hasMatch(digits);
    return RegExp(r'^\d{7,12}$').hasMatch(digits);
  }

  bool get _isFormValid =>
      _nameController.text.trim().isNotEmpty &&
      _isPhoneValid &&
      _passwordController.text.length >= 8 &&
      _confirmPasswordController.text == _passwordController.text &&
      _addressController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    for (final controller in [
      _nameController,
      _phoneController,
      _passwordController,
      _confirmPasswordController,
      _addressController,
    ]) {
      controller.addListener(_onInputChanged);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _onInputChanged() => setState(() {});

  String? _validatePhone(String? value) {
    if ((value ?? '').trim().isEmpty) return context.tr('phone_required');
    if (!_isPhoneValid) return context.tr('phone_invalid');
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final result = await auth.register(
      name: _nameController.text.trim(),
      phone: phoneForApi(_dialCode, _phoneController.text),
      password: _passwordController.text,
      address: _addressController.text.trim(),
    );
    if (!mounted) return;
    if (result == RegistrationResult.authenticated) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
        (_) => false,
      );
    } else if (result == RegistrationResult.accountCreated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('account_created_login'))),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => LoginPage(
            initialDigits: _phoneController.text,
            initialDialCode: _dialCode,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? context.tr('register_failed')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('create_account')),
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          children: [
            Text(
              context.tr('register_title'),
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              context.tr('register_subtitle'),
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('offline_demo_note'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.primary),
            ),
            const SizedBox(height: 24),
            _label(context, context.tr('name')),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(hintText: context.tr('name_hint')),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? context.tr('name_required')
                  : null,
            ),
            const SizedBox(height: 16),
            _label(context, context.tr('phone')),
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
                        setState(() => _dialCode = country.dialCode ?? '+963');
                      },
                      initialSelection: 'SY',
                      favorite: const ['SY', 'SA', 'AE', 'JO'],
                      dialogTextStyle: TextStyle(color: colors.onSurface),
                      searchDecoration: InputDecoration(
                        hintText: locale.languageCode == 'ar'
                            ? 'ابحث عن الدولة'
                            : 'Search country',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 12,
                      decoration: InputDecoration(
                        hintText: context.tr('phone_hint'),
                        counterText: '',
                      ),
                      validator: _validatePhone,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              context.tr('phone_help'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            _label(context, context.tr('password')),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              maxLength: 64,
              decoration: InputDecoration(
                hintText: context.tr('password_hint'),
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
              validator: (value) {
                if ((value ?? '').isEmpty) {
                  return context.tr('password_required');
                }
                if (value!.length < 8) return context.tr('password_short');
                return null;
              },
            ),
            const SizedBox(height: 16),
            _label(context, context.tr('confirm_password')),
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: context.tr('confirm_password'),
              ),
              validator: (value) {
                if ((value ?? '').isEmpty) {
                  return context.tr('password_required');
                }
                if (value != _passwordController.text) {
                  return context.tr('password_mismatch');
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _label(context, context.tr('address')),
            TextFormField(
              controller: _addressController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(hintText: context.tr('address_hint')),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? context.tr('address_required')
                  : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isFormValid && !auth.isLoading ? _submit : null,
              child: auth.isLoading
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(context.tr('continue')),
            ),
            const SizedBox(height: 12),
            Text(
              context.tr('terms'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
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
}
