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

  test(
    'sends the authenticated notification requests from the collection',
    () async {
      final requests = <http.Request>[];
      final api = ApiService(
        client: MockClient((request) async {
          requests.add(request);
          if (request.url.path.endsWith('/notifications') &&
              request.method == 'GET') {
            return http.Response(
              '{"data":[{"id":1,"data":{"message":"Your request was received"},'
              '"read_at":null}]}',
              200,
            );
          }
          return http.Response('{}', 200);
        }),
        baseUri: Uri.parse('http://localhost:8000/api/'),
        languageCode: () => 'ar',
      );

      final notifications = await api.getNotifications('session-token');
      await api.markNotificationRead('session-token', notifications.single.id);
      await api.markAllNotificationsRead('session-token');
      await api.deleteNotification('session-token', notifications.single.id);
      await api.updateFcmToken('session-token', 'device-token');

      expect(notifications.single.message, 'Your request was received');
      expect(notifications.single.isRead, isFalse);
      expect(requests.map((request) => request.method), [
        'GET',
        'POST',
        'POST',
        'DELETE',
        'POST',
      ]);
      expect(requests.map((request) => request.url.path), [
        '/api/notifications',
        '/api/notifications/1/read',
        '/api/notifications/read-all',
        '/api/notifications/1',
        '/api/fcm-token',
      ]);
      for (final request in requests) {
        expect(request.headers['authorization'], 'Bearer session-token');
        expect(request.headers['accept-language'], 'ar');
      }
      expect(jsonDecode(requests.last.body), {'fcm_token': 'device-token'});
    },
  );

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
