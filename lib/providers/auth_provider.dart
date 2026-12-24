import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/models/library_notification.dart';
import 'package:user_eqraa/models/user_profile.dart';
import 'package:user_eqraa/services/api_service.dart';

enum RegistrationResult { authenticated, accountCreated, failed }

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._preferences, {ApiService? apiService})
    : _apiService = apiService,
      _isAuthenticated = apiService == null
          ? _preferences.getBool(_sessionKey) ?? false
          : (_preferences.getString(_apiTokenKey)?.isNotEmpty ?? false),
      _user =
          apiService == null ||
              (_preferences.getString(_apiTokenKey)?.isNotEmpty ?? false)
          ? _readCachedUser(_preferences)
          : null;

  static const invalidCredentialsMessage =
      'The phone number or password is incorrect.';
  static const _sessionKey = 'local_demo_session';
  static const _userKey = 'auth_user';
  static const _apiTokenKey = 'api_auth_token';
  static const _accountsKey = 'registered_accounts';
  static const _credentialsKey = 'registered_credentials';

  final SharedPreferences _preferences;
  final ApiService? _apiService;
  UserProfile? _user;
  bool _isAuthenticated;
  bool _isLoading = false;
  String? _errorMessage;
  String? _profileError;

  UserProfile? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get profileError => _profileError;
  bool get isUsingApi => _apiService != null;

  bool accountExists(String phone) =>
      _user?.phone == phone ||
      (_apiService == null && _readAccounts().containsKey(phone));

  Map<String, dynamic> _readAccounts() {
    final raw = _preferences.getString(_accountsKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : {};
    } on FormatException {
      return {};
    }
  }

  Map<String, dynamic> _readCredentials() {
    final raw = _preferences.getString(_credentialsKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : {};
    } on FormatException {
      return {};
    }
  }

  Future<void> _rememberAccount(UserProfile user, {String? oldPhone}) async {
    final accounts = _readAccounts();
    if (oldPhone != null) accounts.remove(oldPhone);
    accounts[user.phone] = user.toJson();
    if (!await _preferences.setString(_accountsKey, jsonEncode(accounts))) {
      throw StateError('Could not save the local account.');
    }
    if (oldPhone != null && oldPhone != user.phone) {
      final credentials = _readCredentials();
      final credential = credentials.remove(oldPhone);
      if (credential != null) credentials[user.phone] = credential;
      if (!await _preferences.setString(
        _credentialsKey,
        jsonEncode(credentials),
      )) {
        throw StateError('Could not update the local account credentials.');
      }
    }
  }

  Future<void> _rememberCredential(String phone, String password) async {
    final salt = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    final encodedSalt = base64UrlEncode(salt);
    final credentials = _readCredentials();
    credentials[phone] = {
      'salt': encodedSalt,
      'hash': _passwordHash(encodedSalt, password),
    };
    if (!await _preferences.setString(
      _credentialsKey,
      jsonEncode(credentials),
    )) {
      throw StateError('Could not save the local account credentials.');
    }
  }

  Future<bool> login({required String phone, required String password}) async {
    if (phone.trim().isEmpty || password.isEmpty) {
      _failRequest('A phone number and password are required.');
      return false;
    }
    _beginRequest();
    if (_apiService != null) {
      try {
        final response = await _apiService.login(
          phone: phone,
          password: password,
        );
        final token = _extractToken(response);
        if (token == null) {
          throw const ApiException(
            'The server did not return an access token.',
          );
        }
        final profile = await _profileForLogin(response, token);
        await _saveRemoteSession(token, profile);
        _finishRequest();
        return true;
      } on ApiException catch (error) {
        _failRequest(error.message);
        return false;
      } on StateError catch (error) {
        _failRequest(error.message);
        return false;
      }
    }
    try {
      final saved = _readAccounts()[phone];
      final credential = _readCredentials()[phone];
      if (saved is! Map<String, dynamic> ||
          credential is! Map<String, dynamic> ||
          credential['salt'] is! String ||
          credential['hash'] is! String ||
          credential['hash'] !=
              _passwordHash(credential['salt'] as String, password)) {
        _failRequest(invalidCredentialsMessage);
        return false;
      }
      final user = UserProfile.fromJson(saved);
      await _saveLocalSession(user);
      _finishRequest();
      return true;
    } on StateError catch (error) {
      _failRequest(error.message);
      return false;
    }
  }

  Future<RegistrationResult> register({
    required String name,
    required String phone,
    required String password,
    required String address,
  }) async {
    if (name.trim().isEmpty ||
        phone.trim().isEmpty ||
        password.length < 8 ||
        address.trim().isEmpty) {
      _failRequest('Complete all required account details.');
      return RegistrationResult.failed;
    }
    if (accountExists(phone)) {
      _failRequest('An account with this phone number already exists.');
      return RegistrationResult.failed;
    }
    _beginRequest();
    if (_apiService != null) {
      try {
        final response = await _apiService.register(
          name: name,
          phone: phone,
          password: password,
          address: address,
        );
        final token = _extractToken(response);
        if (token == null) {
          _finishRequest();
          return RegistrationResult.accountCreated;
        }
        final responseUser = UserProfile.fromJson(response);
        final user =
            responseUser.name.isNotEmpty && responseUser.phone.isNotEmpty
            ? responseUser
            : UserProfile(
                name: name.trim(),
                phone: phone.trim(),
                address: address.trim(),
              );
        await _saveRemoteSession(token, user);
        _finishRequest();
        return RegistrationResult.authenticated;
      } on ApiException catch (error) {
        _failRequest(error.message);
        return RegistrationResult.failed;
      } on StateError catch (error) {
        _failRequest(error.message);
        return RegistrationResult.failed;
      }
    }
    try {
      await _rememberCredential(phone, password);
      await _saveLocalSession(
        UserProfile(name: name, phone: phone, address: address),
      );
      _finishRequest();
      return RegistrationResult.authenticated;
    } on StateError catch (error) {
      _failRequest(error.message);
      return RegistrationResult.failed;
    }
  }

  Future<void> refreshProfile() async {
    _profileError = null;
    final api = _apiService;
    if (api != null) {
      final token = _preferences.getString(_apiTokenKey);
      if (token == null || token.isEmpty) {
        _profileError =
            'Your library session has expired. Please log in again.';
        notifyListeners();
        return;
      }
      try {
        final profile = await api.getProfile(token);
        await _saveRemoteUser(profile);
      } on ApiException catch (error) {
        _profileError = error.message;
      } on StateError catch (error) {
        _profileError = error.message;
      }
    }
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String address,
    required String paymentInfo,
  }) async {
    final currentUser = _user;
    if (!_isAuthenticated || currentUser == null) {
      throw StateError('Cannot update a profile without a local session.');
    }
    if (name.trim().isEmpty || phone.trim().isEmpty) {
      throw StateError('A name and phone number are required.');
    }
    _beginRequest();
    if (_apiService != null) {
      try {
        final token = _preferences.getString(_apiTokenKey);
        if (token == null || token.isEmpty) {
          throw StateError(
            'Your library session has expired. Please log in again.',
          );
        }
        await _apiService.updateProfile(
          token: token,
          address: address.trim(),
          paymentInfo: paymentInfo.trim(),
        );
        await _saveRemoteUser(
          UserProfile(
            name: currentUser.name,
            phone: currentUser.phone,
            address: address.trim(),
            paymentInfo: paymentInfo.trim(),
          ),
        );
        _finishRequest();
        return;
      } on ApiException catch (error) {
        _failRequest(error.message);
        rethrow;
      } on StateError catch (error) {
        _failRequest(error.message);
        rethrow;
      }
    }
    try {
      await _saveLocalSession(
        UserProfile(
          name: name.trim(),
          phone: phone.trim(),
          address: address,
          paymentInfo: paymentInfo,
        ),
      );
      _finishRequest();
    } on StateError catch (error) {
      _failRequest(error.message);
      rethrow;
    }
  }

  Future<void> logout() async {
    _beginRequest();
    if (_apiService != null) {
      try {
        final token = _preferences.getString(_apiTokenKey);
        if (token == null || token.isEmpty) {
          throw StateError(
            'Your library session has expired. Please log in again.',
          );
        }
        await _apiService.logout(token);
        await _preferences.remove(_apiTokenKey);
        await _preferences.remove(_sessionKey);
        await _preferences.remove(_userKey);
        _isAuthenticated = false;
        _user = null;
        _finishRequest();
        return;
      } on ApiException catch (error) {
        _failRequest(error.message);
        rethrow;
      } on StateError catch (error) {
        _failRequest(error.message);
        rethrow;
      }
    }
    try {
      final current = _user;
      if (current != null) await _rememberAccount(current);
      final sessionRemoved = await _preferences.remove(_sessionKey);
      final userRemoved = await _preferences.remove(_userKey);
      if (!sessionRemoved || !userRemoved) {
        throw StateError('Could not clear the saved local session.');
      }
      _isAuthenticated = false;
      _user = null;
      _finishRequest();
    } on StateError catch (error) {
      _failRequest(error.message);
      rethrow;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<List<LibraryNotification>> getNotifications() async {
    final api = _apiService;
    final token = _preferences.getString(_apiTokenKey);
    if (api == null || token == null || token.isEmpty) {
      throw StateError('Notifications require an authenticated API session.');
    }
    return api.getNotifications(token);
  }

  Future<void> markNotificationRead(String id) async {
    final api = _apiService;
    final token = _preferences.getString(_apiTokenKey);
    if (api == null || token == null || token.isEmpty) {
      throw StateError('Notifications require an authenticated API session.');
    }
    await api.markNotificationRead(token, id);
  }

  Future<void> markAllNotificationsRead() async {
    final api = _apiService;
    final token = _preferences.getString(_apiTokenKey);
    if (api == null || token == null || token.isEmpty) {
      throw StateError('Notifications require an authenticated API session.');
    }
    await api.markAllNotificationsRead(token);
  }

  Future<void> deleteNotification(String id) async {
    final api = _apiService;
    final token = _preferences.getString(_apiTokenKey);
    if (api == null || token == null || token.isEmpty) {
      throw StateError('Notifications require an authenticated API session.');
    }
    await api.deleteNotification(token, id);
  }

  Future<void> updateFcmToken(String fcmToken) async {
    final api = _apiService;
    final token = _preferences.getString(_apiTokenKey);
    if (api == null || token == null || token.isEmpty) {
      throw StateError(
        'Push notifications require an authenticated API session.',
      );
    }
    await api.updateFcmToken(token, fcmToken);
  }

  Future<UserProfile> _profileForLogin(
    Map<String, dynamic> response,
    String token,
  ) async {
    final profile = UserProfile.fromJson(response);
    if (profile.name.isNotEmpty && profile.phone.isNotEmpty) return profile;
    return _apiService!.getProfile(token);
  }

  String? _extractToken(Map<String, dynamic> response) {
    Map<String, dynamic>? current = response;
    for (var depth = 0; current != null && depth < 4; depth++) {
      for (final key in ['token', 'access_token']) {
        final value = current[key];
        if (value is String && value.isNotEmpty) return value;
      }
      final nested = current['data'];
      current = nested is Map<String, dynamic> ? nested : null;
    }
    return null;
  }

  Future<void> _saveRemoteSession(String token, UserProfile user) async {
    if (!await _preferences.setString(_userKey, jsonEncode(user.toJson()))) {
      throw StateError('Could not save the library profile.');
    }
    if (!await _preferences.setString(_apiTokenKey, token)) {
      throw StateError('Could not save the library session.');
    }
    _user = user;
    _isAuthenticated = true;
  }

  Future<void> _saveRemoteUser(UserProfile user) async {
    if (!await _preferences.setString(_userKey, jsonEncode(user.toJson()))) {
      throw StateError('Could not save the library profile.');
    }
    _user = user;
  }

  Future<void> _saveLocalSession(UserProfile user) async {
    final savedUser = await _preferences.setString(
      _userKey,
      jsonEncode(user.toJson()),
    );
    if (!savedUser) throw StateError('Could not save the local profile.');

    final savedSession = await _preferences.setBool(_sessionKey, true);
    if (!savedSession) throw StateError('Could not save the local session.');

    await _rememberAccount(user, oldPhone: _user?.phone);
    _user = user;
    _isAuthenticated = true;
  }

  void _beginRequest() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
  }

  void _finishRequest() {
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  void _failRequest(String message) {
    _isLoading = false;
    _errorMessage = message;
    notifyListeners();
  }

  static UserProfile? _readCachedUser(SharedPreferences preferences) {
    final cached = preferences.getString(_userKey);
    if (cached == null) return null;
    try {
      final decoded = jsonDecode(cached);
      if (decoded is Map<String, dynamic>) return UserProfile.fromJson(decoded);
    } on FormatException {
      return null;
    }
    return null;
  }

  static String _passwordHash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();
}
