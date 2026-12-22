import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/providers/auth_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'registration creates a persistent local session without saving password',
    () async {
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

      final restored = AuthProvider(preferences);
      expect(restored.isAuthenticated, isTrue);
      expect(restored.user?.phone, '0912345678');
    },
  );

  test(
    'local login accepts a valid form and logout clears the local session',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final auth = AuthProvider(preferences);

      final success = await auth.login(
        phone: '0912345678',
        password: 'any-demo-password',
        displayName: 'قارئ',
      );

      expect(success, isTrue);
      expect(auth.user?.name, 'قارئ');
      await auth.logout();
      expect(auth.isAuthenticated, isFalse);
      expect(preferences.getBool('local_demo_session'), isNull);
    },
  );
}
