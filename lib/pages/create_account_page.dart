import 'package:flutter/material.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/services.dart';
import 'package:user_eqraa/pages/otp_page.dart';

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  String _dialCode = '+963';
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  TextEditingController _nameController = TextEditingController();
  TextEditingController _passwordController = TextEditingController();
  TextEditingController _confirmPasswordController = TextEditingController();
  TextEditingController _phoneController = TextEditingController();
  TextEditingController _addressController = TextEditingController();
  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    for (final contoller in [
      _nameController,
      _passwordController,
      _confirmPasswordController,
      _phoneController,
      _addressController,
    ]) {
      contoller.addListener(() => setState(() {}));
    }
  }

  String? _validateName(String? v) {
    if (v == null || v.trim().isEmpty) return 'Please enter the username';
    return null;
  }

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Please enter a password';
    if (v.length < 8 || v.length > 20) {
      return 'Password must be between 8 and 20 characters';
    }
    return null;
  }

  String? _validateConfirmPassword(String? v) {
    if (v == null || v.isEmpty) return 'Please confirm your password';
    if (v != _passwordController.text) return 'Passwords do not match';
    return null;
  }

  String? _validatePhone(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Please enter your phone number';
    if (_dialCode == '+963') {
      if (!RegExp(r'^9\d{8}$').hasMatch(value)) {
        return 'Enter a valid Syrian number (9XX XXX XXX)';
      }
    } else if (!RegExp(r'^\d{7,9}$').hasMatch(value)) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  String? _validateAddress(String? v) {
    if (v == null || v.trim().isEmpty) return 'Please enter your address';
    return null;
  }

  bool get _isFormValid =>
      _validateName(_nameController.text) == null &&
      _validatePassword(_passwordController.text) == null &&
      _validateConfirmPassword(_confirmPasswordController.text) == null &&
      _validatePhone(_phoneController.text) == null &&
      _validateAddress(_addressController.text) == null;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );

  void _goToOTP() {
    final phone = '$_dialCode${_phoneController.text.trim()}';
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OTPPage(phoneNumber: phone)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffEAE9E3),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    customBorder: CircleBorder(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F1EC),
                        shape: BoxShape.circle,
                        border: Border.all(color: Color(0xFFE4E1DA)),
                      ),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                  ),
                  SizedBox(width: 15),
                  Container(
                    width: 50,
                    height: 50,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color.fromARGB(255, 210, 209, 209),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/images/Logo.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                 Spacer(),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(
                      'Create account',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color.fromARGB(255, 112, 111, 111),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        child: Text(
                          'Enter your name',
                          style: TextStyle(
                            fontSize: 20,
                            color: Color(0xff1F2A26),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextFormField(
                          controller: _nameController,
                          keyboardType: TextInputType.text,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[a-zA-Z ]'),
                            ),
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter the username';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            hintText: 'Username',
                            counterText: '',
                            filled: true,
                            fillColor: Colors.white,
                            border: _border(Colors.grey.shade300),
                            enabledBorder: _border(Colors.grey.shade300),
                            focusedBorder: _border(const Color(0xff245C4A)),
                          ),
                        ),
                      ),
                      SizedBox(height: 5),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        child: Text(
                          'Enter your password',
                          style: TextStyle(
                            fontSize: 20,
                            color: Color(0xff1F2A26),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          keyboardType: TextInputType.visiblePassword,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[\x21-\x7E]'),
                            ),
                          ],
                          validator: _validatePassword,
                          maxLength: 20,
                          decoration: InputDecoration(
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: Colors.grey.shade600,
                              ),
                              onPressed: () {
                                setState(
                                  () => _obscurePassword = !_obscurePassword,
                                );
                              },
                            ),
                            hintText: 'Confirm Password',
                            counterText: '',
                            filled: true,
                            fillColor: Colors.white,
                            border: _border(Colors.grey.shade300),
                            enabledBorder: _border(Colors.grey.shade300),
                            focusedBorder: _border(const Color(0xff245C4A)),
                            errorBorder: _border(Colors.red),
                            focusedErrorBorder: _border(Colors.red),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        child: Text(
                          'Confirm your password',
                          style: TextStyle(
                            fontSize: 20,
                            color: Color(0xff1F2A26),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscurePassword,
                          keyboardType: TextInputType.visiblePassword,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[\x21-\x7E]'),
                            ),
                          ],
                          maxLength: 20,
                          validator: _validateConfirmPassword,
                          decoration: InputDecoration(
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: Colors.grey.shade600,
                              ),
                              onPressed: () {
                                setState(
                                  () => _obscurePassword = !_obscurePassword,
                                );
                              },
                            ),
                            hintText: 'Confirm Password',
                            counterText: '',
                            filled: true,
                            fillColor: Colors.white,
                            border: _border(Colors.grey.shade300),
                            enabledBorder: _border(Colors.grey.shade300),
                            focusedBorder: _border(const Color(0xff245C4A)),
                            errorBorder: _border(Colors.red),
                            focusedErrorBorder: _border(Colors.red),
                          ),
                        ),
                      ),
                      SizedBox(height: 5),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        child: Text(
                          'Enter your address',
                          style: TextStyle(
                            fontSize: 20,
                            color: Color(0xff1F2A26),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextFormField(
                          controller: _addressController,
                          keyboardType: TextInputType.streetAddress,
                          textCapitalization: TextCapitalization.sentences,
                          validator: _validateAddress,
                          decoration: InputDecoration(
                            hintText: 'e.g. Damascus - Mazzeh',
                            counterText: '',
                            filled: true,
                            fillColor: Colors.white,
                            border: _border(Colors.grey.shade300),
                            enabledBorder: _border(Colors.grey.shade300),
                            focusedBorder: _border(const Color(0xff245C4A)),
                            errorBorder: _border(Colors.red),
                            focusedErrorBorder: _border(Colors.red),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: 15, top: 20, right: 15),
                        child: Text(
                          'Enter your phone number',
                          style: TextStyle(
                            fontSize: 20,
                            color: Color(0xff1F2A26),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'We will send you a numeric verification code to confirm your account at Iqraa Library.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color.fromARGB(255, 112, 111, 111),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: 15, top: 10, right: 15),
                        child: Text(
                          'Phone number',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: CountryCodePicker(
                                onChanged: (country) {
                                  setState(
                                    () =>
                                        _dialCode = country.dialCode ?? '+963',
                                  );
                                },
                                initialSelection: 'SY',
                                favorite: ['SY', 'SA', 'AE', 'JO'],
                                showCountryOnly: false,
                                showOnlyCountryWhenClosed: false,
                                alignLeft: false,
                                padding: EdgeInsets.symmetric(horizontal: 4),
                              ),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                maxLength: 9,
                                validator: _validatePhone,
                                decoration: InputDecoration(
                                  hintText: '9XX XXX XXX',
                                  counterText: '',
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: _border(Colors.grey.shade300),
                                  enabledBorder: _border(Colors.grey.shade300),
                                  focusedBorder: _border(
                                    const Color(0xff245C4A),
                                  ),
                                  errorBorder: _border(Colors.red),
                                  focusedErrorBorder: _border(Colors.red),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'Ensure that you enter a valid phone number to receive loan notifications.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color.fromARGB(255, 112, 111, 111),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 360),
                      child: FractionallySizedBox(
                        widthFactor: 0.85,
                        child: SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.065,
                          child: ElevatedButton(
                            onPressed: _isFormValid ? _goToOTP : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff245C4A),
                              disabledBackgroundColor: const Color(
                                0x66245C4A,
                              ), // ضيفها
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              'Continue',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'By continuing, you agree to the Terms of Use and Privacy Policy.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color.fromARGB(255, 112, 111, 111),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
