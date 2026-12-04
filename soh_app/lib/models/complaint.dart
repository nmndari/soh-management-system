/// Санал гомдол / засварын хүсэлт (GET /app/complaints, /app/complaints/:id).
class Complaint {
  const Complaint({
    required this.id,
    required this.type,
    required this.title,
    required this.content,
    required this.status,
    this.category,
    this.createdAt,
    this.resolvedAt,
    this.replyCount = 0,
    this.replies = const [],
  });

  final int id;

  /// complaint | maintenance
  final String type;
  final String title;
  final String content;

  /// new | in_progress | resolved | rejected
  final String status;
  final String? category;
  final DateTime? createdAt;
  final DateTime? resolvedAt;
  final int replyCount;
  final List<ComplaintReply> replies;

  static const typeLabels = {
    'complaint': 'Санал гомдол',
    'maintenance': 'Засварын хүсэлт',
  };

  static const statusLabels = {
    'new': 'Шинэ',
    'in_progress': 'Шийдвэрлэж байна',
    'resolved': 'Шийдвэрлэсэн',
    'rejected': 'Татгалзсан',
  };

  String get typeLabel => typeLabels[type] ?? type;
  String get statusLabel => statusLabels[status] ?? status;

  factory Complaint.fromJson(Map<String, dynamic> json) => Complaint(
    id: _int(json['id']) ?? 0,
    type: (json['type'] as String?) ?? 'complaint',
    title: (json['title'] as String?) ?? '',
    content: (json['content'] as String?) ?? '',
    status: (json['status'] as String?) ?? 'new',
    category: json['category'] as String?,
    createdAt: _date(json['createdAt']),
    resolvedAt: _date(json['resolvedAt']),
    replyCount: _int(json['replyCount']) ?? 0,
    replies:
        json['replies'] is List
            ? (json['replies'] as List)
                .whereType<Map<String, dynamic>>()
                .map(ComplaintReply.fromJson)
                .toList()
            : const [],
  );
}

class ComplaintReply {
  const ComplaintReply({
    required this.id,
    required this.fromAdmin,
    required this.message,
    this.authorName,
    this.createdAt,
  });

  final int id;
  final bool fromAdmin;
  final String message;
  final String? authorName;
  final DateTime? createdAt;

  factory ComplaintReply.fromJson(Map<String, dynamic> json) => ComplaintReply(
    id: _int(json['id']) ?? 0,
    fromAdmin: json['authorType'] == 'admin',
    message: (json['message'] as String?) ?? '',
    authorName: json['authorName'] as String?,
    createdAt: _date(json['createdAt']),
  );
}

/// Гомдлын ангилал (GET /app/config → categories.complaint)
class ComplaintCategory {
  const ComplaintCategory({required this.id, required this.name});

  final int id;
  final String name;
}

int? _int(Object? value) =>
    value is int ? value : int.tryParse('${value ?? ''}');

DateTime? _date(Object? value) =>
    DateTime.tryParse((value as String?) ?? '')?.toLocal();
