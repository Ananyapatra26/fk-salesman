import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String _tokenKey = 'auth_token';
  static const String _mobileKey = 'user_mobile';
  static const String _dialingCodeKey = 'user_dialing_code';
  static const String _clientKey = 'selected_client';

  static SharedPreferences? _prefs;
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static String? _token;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    // Securely retrieve token from FlutterSecureStorage
    try {
      _token = await _secureStorage.read(key: _tokenKey);
    } catch (_) {
      _token = null;
    }

    // Migration / cleanup: Remove token from SharedPreferences if previously stored there
    if (_prefs?.containsKey(_tokenKey) == true) {
      final legacyToken = _prefs?.getString(_tokenKey);
      if ((_token == null || _token!.isEmpty) && legacyToken != null && legacyToken.isNotEmpty) {
        _token = legacyToken;
        await _secureStorage.write(key: _tokenKey, value: legacyToken);
      }
      await _prefs?.remove(_tokenKey);
    }
  }

  /// Saves the token securely in FlutterSecureStorage only (not in SharedPreferences)
  static Future<void> setToken(String token) async {
    _token = token;
    await _secureStorage.write(key: _tokenKey, value: token);
    await _prefs?.remove(_tokenKey);
  }

  static String? getToken() {
    return _token;
  }

  static Future<String?> getSecureToken() async {
    _token = await _secureStorage.read(key: _tokenKey);
    return _token;
  }

  static Future<void> setUserInfo(String mobile, String dialingCode) async {
    await _prefs?.setString(_mobileKey, mobile);
    await _prefs?.setString(_dialingCodeKey, dialingCode);
  }

  static String? getMobile() {
    return _prefs?.getString(_mobileKey);
  }

  static String? getDialingCode() {
    return _prefs?.getString(_dialingCodeKey);
  }

  static Future<void> setClient(String client) async {
    await _prefs?.setString(_clientKey, client);
  }

  static String getClient() {
    return _prefs?.getString(_clientKey) ?? 'laxmipratima';
  }

  static String getBaseUrl() {
    final client = getClient();
    final host = (client == 'shaktiksk' || client == 'shakti')
        ? 'https://shaktiksk.fuelkhata.app'
        : client == 'devtest'
            ? 'https://devtest.fuelkhata.app'
            : 'https://laxmipratima.fuelkhata.app';
    return '$host/api/v1/fsm/app/salesman';
  }

  static bool isLoggedIn() {
    return _token != null && _token!.isNotEmpty;
  }

  static Future<void> logout() async {
    _token = null;
    try {
      await _secureStorage.delete(key: _tokenKey);
    } catch (_) {}

    if (_prefs != null) {
      final client = getClient();
      await _prefs!.clear();
      await setClient(client);
    }
  }
}
