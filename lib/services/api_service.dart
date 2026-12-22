import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:user_eqraa/models/user_profile.dart';

const _configuredApiBaseUrl = String.fromEnvironment('API_BASE_URL');

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiService {
  ApiService({http.Client? client, Uri? baseUri})
    : _client = client ?? http.Client(),
      _baseUri = _withTrailingSlash(
        baseUri ??
            Uri.parse(
              _configuredApiBaseUrl.isNotEmpty
                  ? _configuredApiBaseUrl
                  : _defaultApiBaseUrl,
            ),
      );

  final http.Client _client;
  final Uri _baseUri;
  static const _timeout = Duration(seconds: 20);
  static String get _defaultApiBaseUrl =>
      defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8000/api/'
      : 'http://127.0.0.1:8000/api/';

  Future<Map<String, dynamic>> register({
    required String name,
    required String phone,
    required String password,
    required String address,
  }) {
    return _send(
      'register',
      method: 'POST',
      body: {
        'name': name,
        'phone': phone,
        'password': password,
        'password_confirmation': password,
        'address': address,
      },
    );
  }

  Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) {
    return _send(
      'login',
      method: 'POST',
      body: {'phone': phone, 'password': password},
    );
  }

  Future<UserProfile> getProfile(String token) async {
    final result = await _send('profile', token: token);
    return UserProfile.fromJson(result);
  }

  Future<void> updateProfile({
    required String token,
    required String address,
    required String paymentInfo,
  }) async {
    final request =
        http.MultipartRequest('POST', _baseUri.resolve('profile/update'))
          ..headers['Accept'] = 'application/json'
          ..headers['Authorization'] = 'Bearer $token'
          ..fields['address'] = address
          ..fields['payment_info'] = paymentInfo;

    try {
      final streamed = await _client.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamed);
      _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException('The request timed out.');
    } on http.ClientException {
      throw const ApiException('Could not connect to the library server.');
    }
  }

  Future<void> logout(String token) async {
    await _send('logout', method: 'POST', token: token);
  }

  Future<Map<String, dynamic>> _send(
    String path, {
    String method = 'GET',
    Map<String, Object?>? body,
    String? token,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (token != null) headers['Authorization'] = 'Bearer $token';

    try {
      final response = await switch (method) {
        'POST' =>
          _client
              .post(
                _baseUri.resolve(path),
                headers: headers,
                body: body == null ? null : jsonEncode(body),
              )
              .timeout(_timeout),
        _ =>
          _client
              .get(_baseUri.resolve(path), headers: headers)
              .timeout(_timeout),
      };
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException('The request timed out.');
    } on http.ClientException {
      throw const ApiException('Could not connect to the library server.');
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    Map<String, dynamic> payload = {};
    if (response.body.isNotEmpty) {
      Object? decoded;
      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        throw ApiException(
          'The server returned an invalid response.',
          statusCode: response.statusCode,
        );
      }
      if (decoded is Map<String, dynamic>) {
        payload = decoded;
      } else {
        throw ApiException(
          'The server returned an invalid response.',
          statusCode: response.statusCode,
        );
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _errorMessage(payload) ?? 'The server could not complete your request.',
        statusCode: response.statusCode,
      );
    }
    return payload;
  }

  String? _errorMessage(Map<String, dynamic> payload) {
    final message = payload['message'] ?? payload['error'];
    if (message is String && message.isNotEmpty) return message;
    final errors = payload['errors'];
    if (errors is Map<String, dynamic>) {
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty && value.first is String) {
          return value.first as String;
        }
      }
    }
    return null;
  }

  static Uri _withTrailingSlash(Uri uri) {
    final path = uri.path.endsWith('/') ? uri.path : '${uri.path}/';
    return uri.replace(path: path);
  }
}
