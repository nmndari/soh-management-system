const _maxEmailLength = 150;
const _maxLocalPartLength = 64;

final _emailPattern = RegExp(
  r"^[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+)*@"
  r'[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?'
  r'(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$',
);

String? validateEmail(String email) {
  final trimmedEmail = email.trim();
  if (trimmedEmail.isEmpty) return 'И-мэйл хаягаа оруулна уу.';
  if (trimmedEmail.length > _maxEmailLength) {
    return 'И-мэйл хаяг 150 тэмдэгтээс уртгүй байна.';
  }

  final atIndex = trimmedEmail.indexOf('@');
  if (atIndex > _maxLocalPartLength || !_emailPattern.hasMatch(trimmedEmail)) {
    return 'И-мэйл хаяг буруу байна.';
  }
  return null;
}

String? validateOptionalEmail(String email) {
  if (email.trim().isEmpty) return null;
  return validateEmail(email);
}
