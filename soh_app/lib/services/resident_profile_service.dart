import '../models/resident_profile.dart';
import 'api_client.dart';

class ResidentCommunityInfo {
  const ResidentCommunityInfo({required this.name, required this.address});

  final String name;
  final String address;

  bool get hasInformation =>
      name.trim().isNotEmpty || address.trim().isNotEmpty;

  factory ResidentCommunityInfo.fromJson(Map<String, dynamic> json) {
    final soh = json['soh'];
    final data = soh is Map<String, dynamic> ? soh : const <String, dynamic>{};
    return ResidentCommunityInfo(
      name: (data['name'] as String?) ?? '',
      address: (data['address'] as String?) ?? '',
    );
  }
}

abstract interface class ResidentProfileRepository {
  Future<ResidentProfile> getMe();
  Future<ResidentProfile> updateEmail(String email);
  Future<ResidentCommunityInfo> getCommunityInfo();
}

class ResidentProfileService implements ResidentProfileRepository {
  const ResidentProfileService(this._api);

  final ApiClient _api;

  @override
  Future<ResidentProfile> getMe() async {
    final response = await _api.get('/app/me');
    return _parseProfile(response, 'Профайлын мэдээлэл буруу байна.');
  }

  @override
  Future<ResidentProfile> updateEmail(String email) async {
    final response = await _api.put('/app/me', body: {'email': email.trim()});
    return _parseProfile(
      response,
      'Шинэчилсэн профайлын мэдээлэл буруу байна.',
    );
  }

  @override
  Future<ResidentCommunityInfo> getCommunityInfo() async {
    final response = await _api.get('/app/config');
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('СӨХ-ийн мэдээлэл буруу байна.');
    }
    return ResidentCommunityInfo.fromJson(data);
  }

  ResidentProfile _parseProfile(Map<String, dynamic> response, String error) {
    final data = response['data'];
    if (data is! Map<String, dynamic>) throw ApiException(error);
    return ResidentProfile.fromJson(data);
  }
}
