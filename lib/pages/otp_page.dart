import 'package:flutter/material.dart';
import 'package:user_eqraa/pages/home_page.dart';
import 'package:user_eqraa/pages/login_page.dart';
import 'package:otp_text_field/otp_text_field.dart';
import 'package:otp_text_field/style.dart';

class OTPPage extends StatefulWidget {
  final String phoneNumber;
  const OTPPage({super.key, required this.phoneNumber});

  @override
  State<OTPPage> createState() => _OTPPageState();
}

class _OTPPageState extends State<OTPPage> {
  String _otp = '';
  final _otpController = OtpFieldController();

  void _goToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }

  void _confirm() {
    // ابعت _otp و widget.phoneNumber للـ backend
    debugPrint('OTP: $_otp for ${widget.phoneNumber}');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => HomePage()),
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
                  Spacer(),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(
                      'Verification',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color.fromARGB(255, 112, 111, 111),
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
                'Enter OTP verification code',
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
                'A 6-digit code has been sent to the number ${widget.phoneNumber}',
                style: TextStyle(
                  fontSize: 14,
                  color: Color.fromARGB(255, 112, 111, 111),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final fieldWidth = (constraints.maxWidth - 5 * 8) / 6;
                  return OTPTextField(
                    controller: _otpController,
                    length: 6,
                    width: constraints.maxWidth,
                    fieldWidth: fieldWidth,
                    textFieldAlignment: MainAxisAlignment.spaceBetween,
                    fieldStyle: FieldStyle.box,
                    outlineBorderRadius: 12,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    otpFieldStyle: OtpFieldStyle(
                      backgroundColor: Colors.white,
                      borderColor: Colors.grey.shade300,
                      enabledBorderColor: Colors.grey.shade300,
                      focusBorderColor: const Color(0xff245C4A),
                    ),
                    onChanged: (pin) => setState(() => _otp = pin),
                    onCompleted: (pin) => setState(() => _otp = pin),
                  );
                },
              ),
            ),
            Spacer(),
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
                            onPressed: _otp.length == 6 ? _confirm : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff245C4A),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              'Confirm Code',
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
