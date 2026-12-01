class ResidentProfile {
  const ResidentProfile({
    required this.id,
    required this.lastName,
    required this.firstName,
    required this.phone,
    required this.entrance,
    required this.apartment,
  });

  final Object? id;
  final String lastName;
  final String firstName;
  final String phone;
  final int entrance;
  final String apartment;

  String get displayName => '$lastName $firstName'.trim();

  factory ResidentProfile.fromJson(Map<String, dynamic> json) =>
      ResidentProfile(
        id: json['id'],
        lastName: (json['lastName'] as String?) ?? '',
        firstName: (json['firstName'] as String?) ?? 'Оршин суугч',
        phone: (json['phone'] as String?) ?? '',
        entrance: _intValue(json['entrance']),
        apartment: (json['apartment'] as String?) ?? '',
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'lastName': lastName,
    'firstName': firstName,
    'phone': phone,
    'entrance': entrance,
    'apartment': apartment,
  };
}

int _intValue(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
