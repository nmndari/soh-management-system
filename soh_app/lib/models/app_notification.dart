/// Оршин суугчийн мэдэгдэл (GET /app/notifications).
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.read,
    this.message,
    this.refType,
    this.refId,
    this.createdAt,
  });

  final int id;
  final String type;
  final String title;
  final String? message;
  final String? refType;
  final int? refId;
  final DateTime? createdAt;
  final bool read;

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    type: type,
    title: title,
    message: message,
    refType: refType,
    refId: refId,
    createdAt: createdAt,
    read: read ?? this.read,
  );

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: _int(json['id']) ?? 0,
        type: (json['type'] as String?) ?? '',
        title: (json['title'] as String?) ?? '',
        message: json['message'] as String?,
        refType: json['refType'] as String?,
        refId: _int(json['refId']),
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '')
            ?.toLocal(),
        read: json['read'] == true,
      );

  static int? _int(Object? value) =>
      value is int ? value : int.tryParse('${value ?? ''}');
}

/// Мэдэгдлийн тохиргоо (GET/PUT /app/notification-settings).
/// Утсан дээр гарах мэдэгдэлд үйлчилнэ; апп доторх жагсаалтад бүх мэдэгдэл үлдэнэ.
class NotificationSettings {
  const NotificationSettings({
    this.pushEnabled = true,
    this.announcements = true,
    this.meetings = true,
    this.polls = true,
    this.complaints = true,
  });

  final bool pushEnabled;
  final bool announcements;
  final bool meetings;
  final bool polls;
  final bool complaints;

  NotificationSettings copyWith({
    bool? pushEnabled,
    bool? announcements,
    bool? meetings,
    bool? polls,
    bool? complaints,
  }) => NotificationSettings(
    pushEnabled: pushEnabled ?? this.pushEnabled,
    announcements: announcements ?? this.announcements,
    meetings: meetings ?? this.meetings,
    polls: polls ?? this.polls,
    complaints: complaints ?? this.complaints,
  );

  factory NotificationSettings.fromJson(Map<String, dynamic> json) =>
      NotificationSettings(
        pushEnabled: json['pushEnabled'] != false,
        announcements: json['announcements'] != false,
        meetings: json['meetings'] != false,
        polls: json['polls'] != false,
        complaints: json['complaints'] != false,
      );

  Map<String, dynamic> toJson() => {
    'pushEnabled': pushEnabled,
    'announcements': announcements,
    'meetings': meetings,
    'polls': polls,
    'complaints': complaints,
  };
}
