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

  static const mockResident = ResidentProfile(
    id: 'demo-resident-1',
    lastName: 'Бат',
    firstName: 'Болд',
    phone: '99112233',
    entrance: 1,
    apartment: '12',
  );
  static const demoEmail = 'bold@gmail.com';
  static const demoPassword = 'Resident123!';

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

  Future<void> loginResident({
    required String email,
    required String password,
  }) async {
    final response = await _api.post(
      '/auth/resident/login',
      body: {'email': email.trim(), 'password': password},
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
      authMethod: 'И-мэйл + нууц үг',
    );
  }

  Future<void> loginResidentByPhone({
    required String phone,
    required String password,
  }) async {
    final response = await _api.post(
      '/auth/resident/login-phone',
      body: {'phone': phone.trim(), 'password': password},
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
      authMethod: 'Утас + нууц үг',
    );
  }

  static bool isDemoCredentials(String identifier, String password) =>
      (identifier.trim().toLowerCase() == demoEmail ||
          identifier.trim() == mockResident.phone) &&
      password == demoPassword;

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
      authMethod: 'Утас + нэг удаагийн код',
    );
  }

  Future<void> enterMockResident() => _session.saveLogin(
    accessToken: 'demo-resident-access-token',
    refreshToken: 'demo-resident-refresh-token',
    resident: mockResident,
    rememberMe: true,
    isMock: true,
  );

  Future<void> signOut() async {
    try {
      if (_session.isMock) return;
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
