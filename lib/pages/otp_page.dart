import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;

/// يرجّع true عند نجاح التحقق.
class OtpPage extends StatefulWidget {
  const OtpPage({super.key, required this.phone});

  final String phone;

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final _controller = TextEditingController();
  late String _code;
  Timer? _timer;
  int _seconds = 60;
  bool _wrong = false;

  @override
  void initState() {
    super.initState();
    _sendCode();
  }

  // تجريبي: لاحقًا استبدلها بطلب إرسال الرمز من السيرفر.
  void _sendCode() {
    _code = (100000 + Random.secure().nextInt(900000)).toString();
    _controller.clear();
    _wrong = false;
    _seconds = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _seconds--);
      if (_seconds == 0) timer.cancel();
    });
  }

  void _verify() {
    if (_controller.text == _code) {
      Navigator.pop(context, true);
    } else {
      setState(() => _wrong = true);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text('otp_title'.tr())),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Icon(
              Icons.sms_outlined,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 20),
            Text(
              'otp_enter_code'.tr(),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              widget.phone,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'otp_demo_code'.tr(namedArgs: {'code': _code}),
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(fontSize: 26, letterSpacing: 12),
              decoration: InputDecoration(
                counterText: '',
                errorText: _wrong ? 'otp_wrong_code'.tr() : null,
              ),
              onChanged: (_) => setState(() => _wrong = false),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _controller.text.length == 6 ? _verify : null,
              child: Text('otp_verify'.tr()),
            ),
            TextButton(
              onPressed: _seconds == 0 ? () => setState(_sendCode) : null,
              child: Text(
                _seconds == 0
                    ? 'otp_resend_code'.tr()
                    : 'otp_resend_in'.tr(namedArgs: {'seconds': '$_seconds'}),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
