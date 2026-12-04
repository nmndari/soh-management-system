import 'package:flutter_test/flutter_test.dart';
import 'package:soh_app/validators/email_validator.dart';

void main() {
  group('validateEmail', () {
    test('returns an error for an empty email', () {
      expect(validateEmail(''), 'И-мэйл хаягаа оруулна уу.');
    });

    test('returns an error for an email containing only whitespace', () {
      expect(validateEmail('   \t\n'), 'И-мэйл хаягаа оруулна уу.');
    });

    test('returns an error for invalid email formats', () {
      for (final email in [
        'plain-address',
        'name@',
        '@example.com',
        'name@example',
        'name @example.com',
        'name@@example.com',
        'name@example..com',
        '.name@example.com',
        'name.@example.com',
        'first..last@example.com',
        'name@-example.com',
        'name@example-.com',
      ]) {
        expect(validateEmail(email), 'И-мэйл хаяг буруу байна.', reason: email);
      }
    });

    test(
      'accepts common email formats, including subdomains and plus tags',
      () {
        expect(validateEmail('name@example.com'), isNull);
        expect(validateEmail('first.last+tag@sub.example.com'), isNull);
      },
    );

    test('trims leading and trailing whitespace before validation', () {
      expect(validateEmail('  name@example.com  '), isNull);
    });

    test('accepts a 64-character local part', () {
      final email = '${'a' * 64}@example.com';

      expect(validateEmail(email), isNull);
    });

    test('rejects a local part longer than 64 characters', () {
      final email = '${'a' * 65}@example.com';

      expect(validateEmail(email), 'И-мэйл хаяг буруу байна.');
    });

    test('accepts an address exactly 150 characters long', () {
      final domain = '${'a' * 63}.${'b' * 63}.${'c' * 20}';
      final email = 'x@$domain';

      expect(email.length, 150);
      expect(validateEmail(email), isNull);
    });

    test('rejects an address longer than 150 characters', () {
      final domain = '${'a' * 63}.${'b' * 63}.${'c' * 21}';
      final email = 'x@$domain';

      expect(email.length, 151);
      expect(validateEmail(email), 'И-мэйл хаяг 150 тэмдэгтээс уртгүй байна.');
    });
  });

  group('validateOptionalEmail', () {
    test('accepts an empty optional email', () {
      expect(validateOptionalEmail(''), isNull);
      expect(validateOptionalEmail('  '), isNull);
    });

    test('uses the same format and 150-character rules when provided', () {
      expect(validateOptionalEmail('resident@example.com'), isNull);
      expect(validateOptionalEmail('not-an-email'), 'И-мэйл хаяг буруу байна.');

      final tooLong = '${'a' * 64}@${'b' * 63}.${'c' * 23}';
      expect(tooLong.length, greaterThan(150));
      expect(
        validateOptionalEmail(tooLong),
        'И-мэйл хаяг 150 тэмдэгтээс уртгүй байна.',
      );
    });
  });
}
