class ResidentProfile {
  const ResidentProfile({
    required this.id,
    required this.lastName,
    required this.firstName,
    required this.phone,
    required this.entrance,
    required this.apartment,
    this.email,
    this.floor,
    this.createdAt,
    this.isActive,
  });

  final Object? id;
  final String lastName;
  final String firstName;
  final String phone;
  final int entrance;
  final String apartment;
  final String? email;
  final int? floor;
  final DateTime? createdAt;
  final bool? isActive;

  String get displayName => '$lastName $firstName'.trim();

  factory ResidentProfile.fromJson(Map<String, dynamic> json) =>
      ResidentProfile(
        id: json['id'],
        lastName: (json['lastName'] as String?) ?? '',
        firstName: (json['firstName'] as String?) ?? 'Оршин суугч',
        phone: (json['phone'] as String?) ?? '',
        entrance: _intValue(json['entrance']),
        apartment: (json['apartment'] as String?) ?? '',
        email: json['email'] as String?,
        floor: _nullableIntValue(json['floor']),
        createdAt: _dateTimeValue(json['createdAt']),
        isActive: _boolValue(json['isActive']),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'lastName': lastName,
    'firstName': firstName,
    'phone': phone,
    'entrance': entrance,
    'apartment': apartment,
    'email': email,
    'floor': floor,
    'createdAt': createdAt?.toIso8601String(),
    'isActive': isActive,
  };
}

int _intValue(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

int? _nullableIntValue(Object? value) =>
    value == null
        ? null
        : value is num
        ? value.toInt()
        : int.tryParse('$value');

DateTime? _dateTimeValue(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

bool? _boolValue(Object? value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    if (value.toLowerCase() == 'true' || value == '1') return true;
    if (value.toLowerCase() == 'false' || value == '0') return false;
  }
  return null;
}
