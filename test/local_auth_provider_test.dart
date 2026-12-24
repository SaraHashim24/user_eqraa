import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/providers/auth_provider.dart';
import 'package:user_eqraa/services/api_service.dart';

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

  test('API login stores the returned bearer token and profile', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final api = ApiService(
      client: MockClient((request) async {
        expect(request.url.path, '/api/login');
        expect(request.method, 'POST');
        expect(request.headers['content-type'], 'application/json');
        return http.Response(
          '{"data":{"token":"api-session-token","user":'
          '{"name":"Sara","phone":"0912345678","address":"Damascus"}}}',
          200,
        );
      }),
      baseUri: Uri.parse('http://localhost:8000/api/'),
    );
    final auth = AuthProvider(preferences, apiService: api);

    expect(
      await auth.login(phone: '0912345678', password: 'password123'),
      isTrue,
    );
    expect(auth.isAuthenticated, isTrue);
    expect(auth.user?.name, 'Sara');
    expect(preferences.getString('api_auth_token'), 'api-session-token');
  });

  test('API registration without a token asks the user to log in', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    late http.Request request;
    final api = ApiService(
      client: MockClient((captured) async {
        request = captured;
        return http.Response('{"message":"Account created"}', 201);
      }),
      baseUri: Uri.parse('http://localhost:8000/api/'),
    );
    final auth = AuthProvider(preferences, apiService: api);

    final result = await auth.register(
      name: 'Sara',
      phone: '0912345678',
      password: 'password123',
      address: 'Damascus',
    );

    expect(result, RegistrationResult.accountCreated);
    expect(auth.isAuthenticated, isFalse);
    expect(jsonDecode(request.body), {
      'name': 'Sara',
      'phone': '0912345678',
      'password': 'password123',
      'password_confirmation': 'password123',
      'address': 'Damascus',
    });
  });

  test('API logout revokes the token and clears the saved session', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final requests = <http.Request>[];
    final api = ApiService(
      client: MockClient((request) async {
        requests.add(request);
        if (request.url.path == '/api/login') {
          return http.Response(
            '{"token":"api-session-token","user":'
            '{"name":"Sara","phone":"0912345678"}}',
            200,
          );
        }
        return http.Response('{"message":"Logged out"}', 200);
      }),
      baseUri: Uri.parse('http://localhost:8000/api/'),
    );
    final auth = AuthProvider(preferences, apiService: api);
    await auth.login(phone: '0912345678', password: 'password123');

    await auth.logout();

    expect(requests.last.url.path, '/api/logout');
    expect(requests.last.headers['authorization'], 'Bearer api-session-token');
    expect(auth.isAuthenticated, isFalse);
    expect(auth.user, isNull);
    expect(preferences.getString('api_auth_token'), isNull);
  });
}
