import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/resident_profile.dart';

class SessionStore extends ChangeNotifier {
  SessionStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _accessKey = 'soh_resident_access_token';
  static const _refreshKey = 'soh_resident_refresh_token';
  static const _residentKey = 'soh_resident_profile';
  static const _mockSessionKey = 'soh_resident_mock_session';
  static const _authMethodKey = 'soh_resident_auth_method';

  final FlutterSecureStorage _storage;

  String? _accessToken;
  String? _refreshToken;
  ResidentProfile? _resident;
  bool _remembered = false;
  bool _isMock = false;
  String? _authMethod;
  bool _isRestoring = true;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  ResidentProfile? get resident => _resident;
  bool get isMock => _isMock;
  String? get authMethod => _authMethod;
  bool get isAuthenticated => _accessToken != null && _accessToken!.isNotEmpty;
  bool get isRestoring => _isRestoring;
  bool get isRemembered => _remembered;

  Future<void> restore() async {
    try {
      final access = await _storage.read(key: _accessKey);
      final refresh = await _storage.read(key: _refreshKey);
      final profile = await _storage.read(key: _residentKey);
      final mockSession = await _storage.read(key: _mockSessionKey);
      final authMethod = await _storage.read(key: _authMethodKey);
      if (access != null &&
          access.isNotEmpty &&
          refresh != null &&
          refresh.isNotEmpty &&
          (mockSession != 'true' || kDebugMode)) {
        _accessToken = access;
        _refreshToken = refresh;
        _remembered = true;
        _isMock = mockSession == 'true';
        _authMethod = authMethod;
        if (profile != null) {
          final decoded = jsonDecode(profile);
          if (decoded is Map<String, dynamic>)
            _resident = ResidentProfile.fromJson(decoded);
        }
      } else {
        await _deleteStoredSession();
      }
    } catch (_) {
      _accessToken = null;
      _refreshToken = null;
      _resident = null;
      _remembered = false;
      _isMock = false;
      _authMethod = null;
      try {
        await _deleteStoredSession();
      } catch (_) {}
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
  }

  Future<void> saveLogin({
    required String accessToken,
    required String refreshToken,
    required ResidentProfile resident,
    required bool rememberMe,
    bool isMock = false,
    String? authMethod,
  }) async {
    try {
      if (rememberMe) {
        await _storage.write(key: _accessKey, value: accessToken);
        await _storage.write(key: _refreshKey, value: refreshToken);
        await _storage.write(
          key: _residentKey,
          value: jsonEncode(resident.toJson()),
        );
        if (isMock) {
          await _storage.write(key: _mockSessionKey, value: 'true');
        } else {
          await _storage.delete(key: _mockSessionKey);
        }
        if (authMethod != null) {
          await _storage.write(key: _authMethodKey, value: authMethod);
        } else {
          await _storage.delete(key: _authMethodKey);
        }
      } else {
        await _deleteStoredSession();
      }
    } catch (_) {
      try {
        await _deleteStoredSession();
      } catch (_) {}
      rethrow;
    }

    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _resident = resident;
    _remembered = rememberMe;
    _isMock = isMock;
    _authMethod = authMethod;
    notifyListeners();
  }

  Future<void> updateTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    if (_remembered) {
      await _storage.write(key: _accessKey, value: accessToken);
      await _storage.write(key: _refreshKey, value: refreshToken);
    }
  }

  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    _resident = null;
    _remembered = false;
    _isMock = false;
    _authMethod = null;
    try {
      await _deleteStoredSession();
    } catch (_) {
      // Keep the in-memory session cleared if platform storage is unavailable.
    } finally {
      notifyListeners();
    }
  }

  Future<void> _deleteStoredSession() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _residentKey);
    await _storage.delete(key: _mockSessionKey);
    await _storage.delete(key: _authMethodKey);
  }
}
