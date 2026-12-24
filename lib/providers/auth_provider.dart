import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_eqraa/models/user_profile.dart';

enum RegistrationResult { authenticated, accountCreated, failed }

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._preferences)
    : _isAuthenticated = _preferences.getBool(_sessionKey) ?? false,
      _user = _readCachedUser(_preferences);

  static const invalidCredentialsMessage =
      'The phone number or password is incorrect.';
  static const _sessionKey = 'local_demo_session';
  static const _userKey = 'auth_user';
  static const _accountsKey = 'registered_accounts';
  static const _credentialsKey = 'registered_credentials';

  final SharedPreferences _preferences;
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

  bool accountExists(String phone) =>
      _user?.phone == phone || _readAccounts().containsKey(phone);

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
