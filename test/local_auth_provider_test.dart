import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/providers/auth_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('registration stores credentials without saving the password', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final auth = AuthProvider(preferences);

    final result = await auth.register(
      name: 'Sara',
      phone: '0912345678',
      password: 'demo-password',
      address: 'Damascus',
    );

    expect(result, RegistrationResult.authenticated);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.user?.name, 'Sara');
    expect(auth.user?.address, 'Damascus');
    expect(
      preferences.getString('auth_user'),
      isNot(contains('demo-password')),
    );
    expect(
      preferences.getString('registered_credentials'),
      isNot(contains('demo-password')),
    );

    final restored = AuthProvider(preferences);
    expect(restored.isAuthenticated, isTrue);
    expect(restored.user?.phone, '0912345678');
    await restored.logout();

    expect(
      await restored.login(phone: '0912345678', password: 'incorrect-password'),
      isFalse,
    );
    expect(
      await restored.login(phone: '0912345678', password: 'demo-password'),
      isTrue,
    );
  });

  test('login rejects unregistered phone numbers', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final auth = AuthProvider(preferences);

    expect(
      await auth.login(phone: '0912345678', password: 'any-demo-password'),
      isFalse,
    );
    expect(auth.isAuthenticated, isFalse);
  });

  test('changing the account phone keeps its password login valid', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final auth = AuthProvider(preferences);
    await auth.register(
      name: 'Sara',
      phone: '0912345678',
      password: 'demo-password',
      address: 'Damascus',
    );
    await auth.updateProfile(
      name: 'Sara',
      phone: '0998765432',
      address: 'Damascus',
      paymentInfo: '',
    );
    await auth.logout();

    expect(
      await auth.login(phone: '0998765432', password: 'demo-password'),
      isTrue,
    );
    expect(auth.user?.phone, '0998765432');
    expect(
      await auth.login(phone: '0912345678', password: 'demo-password'),
      isFalse,
    );
  });

  test('registration rejects a duplicate phone number', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final auth = AuthProvider(preferences);
    await auth.register(
      name: 'Sara',
      phone: '0912345678',
      password: 'demo-password',
      address: 'Damascus',
    );

    final result = await auth.register(
      name: 'Sara 2',
      phone: '0912345678',
      password: 'another-password',
      address: 'Damascus',
    );

    expect(result, RegistrationResult.failed);
    expect(auth.user?.name, 'Sara');
  });
}
