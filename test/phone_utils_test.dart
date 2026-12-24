import 'package:flutter_test/flutter_test.dart';
import 'package:user_eqraa/core/helpers/phone_utils.dart';

void main() {
  test('converts Syrian local numbers to the API format', () {
    expect(phoneForApi('+963', '912345678'), '0912345678');
  });

  test('uses international format for non-Syrian numbers', () {
    expect(phoneForApi('+966', '501234567'), '+966501234567');
  });
}
