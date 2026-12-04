import 'package:flutter_test/flutter_test.dart';
import 'package:soh_app/models/resident_profile.dart';

void main() {
  group('ResidentProfile.fromJson', () {
    test('parses profile fields returned by the API', () {
      final profile = ResidentProfile.fromJson({
        'id': 12,
        'lastName': 'Бат',
        'firstName': 'Болд',
        'phone': '99112233',
        'email': 'bold@example.com',
        'entrance': 2,
        'floor': 5,
        'apartment': '24A',
        'createdAt': '2026-11-20T10:30:00Z',
        'isActive': true,
      });

      expect(profile.displayName, 'Бат Болд');
      expect(profile.email, 'bold@example.com');
      expect(profile.floor, 5);
      expect(profile.apartment, '24A');
      expect(profile.createdAt, DateTime.parse('2026-11-20T10:30:00Z'));
      expect(profile.isActive, isTrue);
    });

    test('leaves optional account fields absent when the API omits them', () {
      final profile = ResidentProfile.fromJson({
        'id': 12,
        'lastName': 'Бат',
        'firstName': 'Болд',
        'phone': '99112233',
        'entrance': 1,
        'apartment': '12',
      });

      expect(profile.email, isNull);
      expect(profile.floor, isNull);
      expect(profile.createdAt, isNull);
      expect(profile.isActive, isNull);
    });
  });
}
