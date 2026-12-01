import '../models/resident_profile.dart';
import 'api_client.dart';
import 'session_store.dart';

class OtpChallenge {
  const OtpChallenge({required this.expiresIn, this.developmentCode});

  final int expiresIn;
  final String? developmentCode;
}

class AuthService {
  const AuthService(this._api, this._session);

  final ApiClient _api;
  final SessionStore _session;

  Future<OtpChallenge> requestOtp(String phone) async {
    final response = await _api.post(
      '/auth/resident/request-otp',
      body: {'phone': phone.trim()},
    );
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Код илгээх хүсэлтийн хариу буруу байна.');
    }
    return OtpChallenge(
      expiresIn:
          data['expiresIn'] is num ? (data['expiresIn'] as num).toInt() : 120,
      developmentCode: data['devCode']?.toString(),
    );
  }

  Future<void> verifyOtp({required String phone, required String code}) async {
    final response = await _api.post(
      '/auth/resident/verify-otp',
      body: {'phone': phone.trim(), 'code': code.trim()},
    );
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Нэвтрэх хүсэлтийн хариу буруу байна.');
    }
    final access = data['accessToken'] as String?;
    final refresh = data['refreshToken'] as String?;
    final profile = data['resident'];
    if (access == null || refresh == null || profile is! Map<String, dynamic>) {
      throw const ApiException('Нэвтрэх хүсэлтийн хариу дутуу байна.');
    }
    await _session.saveLogin(
      accessToken: access,
      refreshToken: refresh,
      resident: ResidentProfile.fromJson(profile),
      rememberMe: true,
    );
  }

  Future<void> signOut() async {
    try {
      final refreshToken = _session.refreshToken;
      await _api.post(
        '/auth/logout',
        body: {if (refreshToken != null) 'refreshToken': refreshToken},
      );
    } catch (_) {
      // Локал нэвтрэлтийг сервер хариу өгөхгүй байсан ч дуусгана.
    } finally {
      await _session.clear();
    }
  }
}
