import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:user_eqraa/core/helpers/phone_utils.dart';
import 'package:user_eqraa/pages/home_page.dart';
import 'package:user_eqraa/pages/login_page.dart';
import 'package:user_eqraa/pages/otp_page.dart';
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
    if ((value ?? '').trim().isEmpty) return 'phone_required'.tr();
    if (!_isPhoneValid) return 'phone_invalid'.tr();
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final phone = phoneForApi(_dialCode, _phoneController.text);
    if (auth.accountExists(phone)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('account_exists'.tr())));
      return;
    }
    final verified = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => OtpPage(phone: phone)),
    );
    if (verified != true || !mounted) return;
    final result = await auth.register(
      name: _nameController.text.trim(),
      phone: phone,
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('account_created_login'.tr())));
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
        SnackBar(content: Text(auth.errorMessage ?? 'register_failed'.tr())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('create_account'.tr()),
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
              'register_title'.tr(),
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'register_subtitle'.tr(),
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Text(
              'offline_demo_note'.tr(),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.primary),
            ),
            const SizedBox(height: 24),
            _label(context, 'name'.tr()),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(hintText: 'name_hint'.tr()),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'name_required'.tr() : null,
            ),
            const SizedBox(height: 16),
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
                        setState(() => _dialCode = country.dialCode ?? '+963');
                      },
                      initialSelection: 'SY',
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
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 12,
                      decoration: InputDecoration(
                        hintText: 'phone_hint'.tr(),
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
              'phone_help'.tr(),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            _label(context, 'password'.tr()),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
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
              validator: (value) {
                if ((value ?? '').isEmpty) {
                  return 'password_required'.tr();
                }
                if (value!.length < 8) return 'password_short'.tr();
                return null;
              },
            ),
            const SizedBox(height: 16),
            _label(context, 'confirm_password'.tr()),
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(hintText: 'confirm_password'.tr()),
              validator: (value) {
                if ((value ?? '').isEmpty) {
                  return 'password_required'.tr();
                }
                if (value != _passwordController.text) {
                  return 'password_mismatch'.tr();
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _label(context, 'address'.tr()),
            TextFormField(
              controller: _addressController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(hintText: 'address_hint'.tr()),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'address_required'.tr() : null,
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
                  : Text('continue'.tr()),
            ),
            const SizedBox(height: 12),
            Text(
              'terms'.tr(),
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
