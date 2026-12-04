import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soh_app/services/api_client.dart';
import 'package:soh_app/services/resident_profile_service.dart';
import 'package:soh_app/services/session_store.dart';

void main() {
  test('uses the existing profile and config endpoints', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/app/config')) {
        return http.Response(
          jsonEncode({
            'data': {
              'soh': {'name': 'СӨХ Manager', 'address': 'Улаанбаатар'},
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      final email =
          request.method == 'PUT'
              ? (jsonDecode(request.body) as Map<String, dynamic>)['email']
                  as String
              : 'resident@example.com';
      return http.Response(
        jsonEncode({
          'data': {
            'id': 5,
            'lastName': 'Бат',
            'firstName': 'Болд',
            'phone': '99112233',
            'email': email,
            'entrance': 1,
            'apartment': '12',
          },
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final api = ApiClient(SessionStore(), client: client);
    final service = ResidentProfileService(api);

    final profile = await service.getMe();
    final updated = await service.updateEmail('updated@example.com');
    final community = await service.getCommunityInfo();

    expect(profile.email, 'resident@example.com');
    expect(updated.email, 'updated@example.com');
    expect(community.name, 'СӨХ Manager');
    expect(requests.map((request) => request.method), ['GET', 'PUT', 'GET']);
    expect(requests.map((request) => request.url.path), [
      '/api/v1/app/me',
      '/api/v1/app/me',
      '/api/v1/app/config',
    ]);
    expect(jsonDecode(requests[1].body), {'email': 'updated@example.com'});
  });
}
