/// Санал асуулга (GET /app/polls, /app/polls/:id).
/// Хаагдахаас өмнө санал тоо, хувь ирэхгүй (сервер нууна).
class Poll {
  const Poll({
    required this.id,
    required this.title,
    required this.status,
    this.description,
    this.oneResponse = true,
    this.myResponded = false,
    this.startsAt,
    this.endsAt,
    this.responseCount,
    this.questions = const [],
  });

  final int id;
  final String title;
  final String? description;

  /// draft | active | closed
  final String status;
  final bool oneResponse;
  final bool myResponded;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final int? responseCount;
  final List<PollQuestion> questions;

  bool get isClosed => status == 'closed';
  bool get notStarted => startsAt != null && startsAt!.isAfter(DateTime.now());

  /// Одоо хариулт илгээж болох эсэх
  bool get canRespond =>
      status == 'active' && !notStarted && !(oneResponse && myResponded);

  String get statusLabel {
    if (isClosed) return 'Хаагдсан';
    if (myResponded) return 'Хариулсан';
    if (notStarted) return 'Эхлээгүй';
    return 'Хариулах';
  }

  factory Poll.fromJson(Map<String, dynamic> json) => Poll(
    id: _int(json['id']) ?? 0,
    title: (json['title'] as String?) ?? '',
    description: json['description'] as String?,
    status: (json['status'] as String?) ?? 'active',
    oneResponse: json['oneResponse'] != false,
    myResponded: json['myResponded'] == true,
    startsAt: _date(json['startsAt']),
    endsAt: _date(json['endsAt']),
    responseCount: _int(json['responseCount']),
    questions:
        json['questions'] is List
            ? (json['questions'] as List)
                .whereType<Map<String, dynamic>>()
                .map(PollQuestion.fromJson)
                .toList()
            : const [],
  );
}

class PollQuestion {
  const PollQuestion({
    required this.id,
    required this.title,
    required this.type,
    this.required = false,
    this.answered,
    this.options = const [],
  });

  final int id;
  final String title;

  /// single | multiple | short | long
  final String type;
  final bool required;
  final int? answered;
  final List<PollOption> options;

  bool get isChoice => type == 'single' || type == 'multiple';
  int get maxLength => type == 'short' ? 200 : 2000;

  factory PollQuestion.fromJson(Map<String, dynamic> json) => PollQuestion(
    id: _int(json['id']) ?? 0,
    title: (json['title'] as String?) ?? '',
    type: (json['type'] as String?) ?? 'single',
    required: json['required'] == true,
    answered: _int(json['answered']),
    options:
        json['options'] is List
            ? (json['options'] as List)
                .whereType<Map<String, dynamic>>()
                .map(PollOption.fromJson)
                .toList()
            : const [],
  );
}

class PollOption {
  const PollOption({
    required this.id,
    required this.text,
    this.votes,
    this.percent,
  });

  final int id;
  final String text;
  final int? votes;
  final double? percent;

  factory PollOption.fromJson(Map<String, dynamic> json) => PollOption(
    id: _int(json['id']) ?? 0,
    text: (json['text'] as String?) ?? '',
    votes: _int(json['votes']),
    percent: (json['percent'] as num?)?.toDouble(),
  );
}

/// Нэг асуултын хариулт (POST /app/polls/:id/vote → answers[])
class PollAnswer {
  const PollAnswer({required this.questionId, this.optionIds, this.text});

  final int questionId;
  final List<int>? optionIds;
  final String? text;

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    if (optionIds != null) 'optionIds': optionIds,
    if (text != null) 'text': text,
  };
}

int? _int(Object? value) =>
    value is int ? value : int.tryParse('${value ?? ''}');

DateTime? _date(Object? value) =>
    DateTime.tryParse((value as String?) ?? '')?.toLocal();
