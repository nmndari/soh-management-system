import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soh_app/models/resident_profile.dart';
import 'package:soh_app/screens/resident_profile_screen.dart';
import 'package:soh_app/services/resident_profile_service.dart';

void main() {
  testWidgets('shows a loading state while the profile request is pending', (
    tester,
  ) async {
    final completer = Completer<ResidentProfile>();
    final service = _FakeProfileService(profileCompleter: completer);

    await tester.pumpWidget(_app(service));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(_sampleProfile());
    await tester.pumpAndSettle();
    expect(find.text('Бат Болд'), findsOneWidget);
  });

  testWidgets('shows demo limitation without calling profile APIs', (
    tester,
  ) async {
    final service = _FakeProfileService();

    await tester.pumpWidget(
      MaterialApp(
        home: ResidentProfileScreen(
          profileService: service,
          unavailableMessage: 'Бодит бүртгэлээр нэвтэрнэ үү.',
        ),
      ),
    );

    expect(find.text('Профайл демо горимд боломжгүй'), findsOneWidget);
    expect(find.text('Бодит бүртгэлээр нэвтэрнэ үү.'), findsOneWidget);
    expect(service.profileRequests, 0);
    expect(service.communityRequests, 0);
  });

  testWidgets(
    'shows profile and community data, hiding unavailable account data',
    (tester) async {
      final service = _FakeProfileService();

      await tester.pumpWidget(_app(service));
      await tester.pumpAndSettle();

      expect(find.text('Бат Болд'), findsOneWidget);
      expect(find.text('99112233'), findsOneWidget);
      expect(find.text('bold@example.com'), findsOneWidget);
      expect(find.text('24-р тоот'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Улаанбаатар хот'),
        260,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Улаанбаатар хот'), findsOneWidget);
      expect(find.text('Бүртгүүлсэн огноо'), findsNothing);
      expect(find.text('Бүртгэлийн төлөв'), findsNothing);
      expect(find.byTooltip('И-мэйл засах'), findsOneWidget);
    },
  );

  testWidgets('edits email with backend length limit and shows success', (
    tester,
  ) async {
    final service = _FakeProfileService();

    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('И-мэйл засах'));
    await tester.pumpAndSettle();

    final emailField = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const ValueKey('resident-email-field')),
        matching: find.byType(TextField),
      ),
    );
    expect(emailField.maxLength, 150);
    await tester.enterText(
      find.byKey(const ValueKey('resident-email-field')),
      'updated@example.com',
    );
    await tester.tap(find.text('Хадгалах'));
    await tester.pumpAndSettle();

    expect(service.updatedEmail, 'updated@example.com');
    expect(find.text('И-мэйл хаяг амжилттай шинэчлэгдлээ.'), findsOneWidget);
    expect(find.text('updated@example.com'), findsOneWidget);
  });

  testWidgets('shows retry state after profile retrieval fails', (
    tester,
  ) async {
    final service = _FakeProfileService(failProfile: true);

    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();

    expect(find.text('Профайл ачаалж чадсангүй'), findsOneWidget);
    expect(find.text('Серверээс алдаа'), findsOneWidget);
    expect(find.text('Дахин оролдох'), findsOneWidget);
  });

  testWidgets('keeps email editing open and shows API update errors', (
    tester,
  ) async {
    final service = _FakeProfileService(failUpdate: true);

    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('И-мэйл засах'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('resident-email-field')),
      'new@example.com',
    );
    await tester.tap(find.text('Хадгалах'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('resident-email-field')), findsOneWidget);
    expect(find.text('И-мэйл шинэчлэхэд алдаа гарлаа'), findsOneWidget);
  });

  testWidgets('shows an empty state when the API returns no resident fields', (
    tester,
  ) async {
    final service = _FakeProfileService(emptyProfile: true);

    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();

    expect(find.text('Профайлын мэдээлэл алга'), findsOneWidget);
    expect(find.text('Таны бүртгэлийн мэдээлэл олдсонгүй.'), findsOneWidget);
  });
}

Widget _app(_FakeProfileService service) =>
    MaterialApp(home: ResidentProfileScreen(profileService: service));

class _FakeProfileService implements ResidentProfileRepository {
  _FakeProfileService({
    this.failProfile = false,
    this.failUpdate = false,
    this.emptyProfile = false,
    this.profileCompleter,
  });

  final bool failProfile;
  final bool failUpdate;
  final bool emptyProfile;
  final Completer<ResidentProfile>? profileCompleter;
  String? updatedEmail;
  int profileRequests = 0;
  int communityRequests = 0;

  @override
  Future<ResidentProfile> getMe() async {
    profileRequests++;
    if (profileCompleter != null) return profileCompleter!.future;
    if (failProfile) throw Exception('Серверээс алдаа');
    if (emptyProfile) {
      return const ResidentProfile(
        id: null,
        lastName: '',
        firstName: '',
        phone: '',
        entrance: 0,
        apartment: '',
      );
    }
    return _profile();
  }

  @override
  Future<ResidentProfile> updateEmail(String email) async {
    if (failUpdate) throw Exception('И-мэйл шинэчлэхэд алдаа гарлаа');
    updatedEmail = email;
    return _profile(email: email);
  }

  @override
  Future<ResidentCommunityInfo> getCommunityInfo() async {
    communityRequests++;
    return const ResidentCommunityInfo(
      name: 'СӨХ Manager',
      address: 'Улаанбаатар хот',
    );
  }

  ResidentProfile _profile({String? email}) => ResidentProfile(
    id: 12,
    lastName: 'Бат',
    firstName: 'Болд',
    phone: '99112233',
    email: email ?? 'bold@example.com',
    entrance: 2,
    floor: 5,
    apartment: '24',
  );
}

ResidentProfile _sampleProfile() => const ResidentProfile(
  id: 12,
  lastName: 'Бат',
  firstName: 'Болд',
  phone: '99112233',
  email: 'bold@example.com',
  entrance: 2,
  floor: 5,
  apartment: '24',
);
