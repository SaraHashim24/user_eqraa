import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:user_eqraa/services/api_service.dart';

void main() {
  test('register posts the fields required by the library API', () async {
    late http.Request capturedRequest;
    final client = MockClient((request) async {
      capturedRequest = request;
      return http.Response('{"message":"Created"}', 201);
    });
    final api = ApiService(
      client: client,
      baseUri: Uri.parse('http://localhost:8000/api/'),
    );

    await api.register(
      name: 'A Reader',
      phone: '0912345678',
      password: 'password123',
      address: 'Damascus',
    );

    expect(capturedRequest.url.path, '/api/register');
    expect(capturedRequest.method, 'POST');
    expect(jsonDecode(capturedRequest.body), {
      'name': 'A Reader',
      'phone': '0912345678',
      'password': 'password123',
      'password_confirmation': 'password123',
      'address': 'Damascus',
    });
  });

  test('reports validation failures from the API', () async {
    final client = MockClient(
      (_) async =>
          http.Response('{"message":"The phone has already been taken."}', 422),
    );
    final api = ApiService(
      client: client,
      baseUri: Uri.parse('http://localhost:8000/api/'),
    );

    expect(
      () => api.login(phone: '0912345678', password: 'password123'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          'The phone has already been taken.',
        ),
      ),
    );
  });

  test('uses the correct loopback host for Windows and Android', () async {
    for (final platform in [TargetPlatform.windows, TargetPlatform.android]) {
      debugDefaultTargetPlatformOverride = platform;
      late http.Request capturedRequest;
      final api = ApiService(
        client: MockClient((request) async {
          capturedRequest = request;
          return http.Response('{}', 200);
        }),
      );

      await api.login(phone: '0912345678', password: 'password123');
      expect(
        capturedRequest.url.host,
        platform == TargetPlatform.android ? '10.0.2.2' : '127.0.0.1',
      );
    }
    debugDefaultTargetPlatformOverride = null;
  });
}
