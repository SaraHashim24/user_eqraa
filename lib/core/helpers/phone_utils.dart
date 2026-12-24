String phoneForApi(String dialCode, String digits) {
  final number = digits.trim();
  if (dialCode == '+963' && number.startsWith('9')) return '0$number';
  return '$dialCode$number';
}
