import 'package:flutter/material.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/services.dart';
import 'package:user_eqraa/pages/otp_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phoneController = TextEditingController();
  String _dialCode = '+963';

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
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

  bool get _isPhoneValid => _validatePhone(_phoneController.text) == null;

  void _sendCode() {
    final phone = '$_dialCode${_phoneController.text.trim()}';
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OTPPage(phoneNumber: phone)),
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );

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
                      'assets/images/logo.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),

                  Spacer(),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(
                      'Eqraa · إقـرأ',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff245C4A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Log in using your phone number to access your borrowing requests and saved books.',
                style: TextStyle(
                  fontSize: 14,
                  color: Color.fromARGB(255, 112, 111, 111),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Phone number',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xffF3F1EC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: CountryCodePicker(
                            onChanged: (country) {
                              setState(
                                () => _dialCode = country.dialCode ?? '+963',
                              );
                            },
                            initialSelection: 'SY',
                            favorite: const ['SY', 'SA', 'AE', 'JO'],
                            showCountryOnly: false,
                            showOnlyCountryWhenClosed: false,
                            alignLeft: false,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.number,
                            maxLength: 9,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: InputDecoration(
                              hintText: '9XX XXX XXX',
                              counterText: '',
                              // الخطأ بيظهر بس بعد ما يبلّش المستخدم يكتب
                              errorText: _phoneController.text.isEmpty
                                  ? null
                                  : _validatePhone(_phoneController.text),
                              filled: true,
                              fillColor: const Color(0xffF3F1EC),
                              border: _border(Colors.grey.shade300),
                              enabledBorder: _border(Colors.grey.shade300),
                              focusedBorder: _border(const Color(0xff245C4A)),
                              errorBorder: _border(Colors.red),
                              focusedErrorBorder: _border(Colors.red),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isPhoneValid ? _sendCode : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff245C4A),
                          disabledBackgroundColor: const Color(0x66245C4A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Send verification code',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
