import 'resident_profile.dart';

class ResidentHome {
  const ResidentHome({
    required this.resident,
    required this.currentCharge,
    required this.latestAnnouncements,
    required this.nextMeeting,
    required this.pendingPolls,
    required this.unreadCount,
  });

  final HomeResident resident;
  final ResidentCharge? currentCharge;
  final List<HomeAnnouncement> latestAnnouncements;
  final HomeMeeting? nextMeeting;
  final int pendingPolls;
  final int unreadCount;

  factory ResidentHome.demo(ResidentProfile resident) {
    final today = DateTime.now();
    final meetingDate = today.add(const Duration(days: 7));
    final period = '${today.year}-${today.month.toString().padLeft(2, '0')}';
    final dueDate =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-10';
    final meetingDay =
        '${meetingDate.year}-${meetingDate.month.toString().padLeft(2, '0')}-${meetingDate.day.toString().padLeft(2, '0')}';

    return ResidentHome(
      resident: HomeResident(
        id: resident.id,
        lastName: resident.lastName,
        firstName: resident.firstName,
        entrance: resident.entrance,
        apartment: resident.apartment,
      ),
      currentCharge: ResidentCharge(
        period: period,
        amount: 35000,
        paidAmount: 15000,
        dueDate: dueDate,
        status: 'partial',
      ),
      latestAnnouncements: const [
        HomeAnnouncement(
          id: 'demo-announcement-1',
          title: 'Орцны цэвэрлэгээний хуваарь',
          date: '2026-12-01',
          category: 'Мэдээлэл',
          preview:
              'Нийтийн эзэмшлийн талбайн цэвэрлэгээ энэ долоо хоногт хуваарийн дагуу хийгдэнэ.',
        ),
        HomeAnnouncement(
          id: 'demo-announcement-2',
          title: 'Усны шугамын засвар',
          date: '2026-11-28',
          category: 'Засвар',
          preview: 'Засварын үеэр ус түр хугацаанд тасалдаж болзошгүй.',
        ),
      ],
      nextMeeting: HomeMeeting(
        id: 'demo-meeting-1',
        title: 'Оршин суугчдын ээлжит хурал',
        date: meetingDay,
        time: '18:00',
        location: 'СӨХ-ийн байр',
      ),
      pendingPolls: 1,
      unreadCount: 2,
    );
  }

  factory ResidentHome.fromJson(Map<String, dynamic> json) {
    final announcements = json['latestAnnouncements'] as List<dynamic>? ?? [];
    final resident =
        json['resident'] is Map<String, dynamic>
            ? json['resident'] as Map<String, dynamic>
            : <String, dynamic>{};
    final charge = json['currentCharge'];
    final meeting = json['nextMeeting'];

    return ResidentHome(
      resident: HomeResident.fromJson(resident),
      currentCharge:
          charge is Map<String, dynamic>
              ? ResidentCharge.fromJson(charge)
              : null,
      latestAnnouncements:
          announcements
              .whereType<Map<String, dynamic>>()
              .map(HomeAnnouncement.fromJson)
              .toList(),
      nextMeeting:
          meeting is Map<String, dynamic>
              ? HomeMeeting.fromJson(meeting)
              : null,
      pendingPolls: _intValue(json['pendingPolls']),
      unreadCount: _intValue(json['unreadCount']),
    );
  }
}

class HomeResident {
  const HomeResident({
    required this.id,
    required this.lastName,
    required this.firstName,
    required this.entrance,
    required this.apartment,
  });

  final Object? id;
  final String lastName;
  final String firstName;
  final int entrance;
  final String apartment;

  String get displayName => '$lastName $firstName'.trim();

  factory HomeResident.fromJson(Map<String, dynamic> json) => HomeResident(
    id: json['id'],
    lastName: (json['lastName'] as String?) ?? '',
    firstName: (json['firstName'] as String?) ?? 'Оршин суугч',
    entrance: _intValue(json['entrance']),
    apartment: (json['apartment'] as String?) ?? '',
  );
}

class ResidentCharge {
  const ResidentCharge({
    required this.period,
    required this.amount,
    required this.paidAmount,
    required this.dueDate,
    required this.status,
  });

  final String period;
  final num amount;
  final num paidAmount;
  final String dueDate;
  final String status;

  num get remaining => (amount - paidAmount).clamp(0, amount);

  factory ResidentCharge.fromJson(Map<String, dynamic> json) => ResidentCharge(
    period: (json['period'] as String?) ?? '',
    amount: _numValue(json['amount']),
    paidAmount: _numValue(json['paidAmount']),
    dueDate: (json['dueDate'] as String?) ?? '',
    status: (json['status'] as String?) ?? 'unpaid',
  );
}

class HomeAnnouncement {
  const HomeAnnouncement({
    required this.id,
    required this.title,
    required this.date,
    required this.category,
    required this.preview,
  });

  final Object? id;
  final String title;
  final String date;
  final String category;
  final String preview;

  factory HomeAnnouncement.fromJson(Map<String, dynamic> json) =>
      HomeAnnouncement(
        id: json['id'],
        title: (json['title'] as String?) ?? 'Мэдээлэл',
        date: (json['date'] as String?) ?? '',
        category: (json['category'] as String?) ?? '',
        preview: (json['preview'] as String?) ?? '',
      );
}

class HomeMeeting {
  const HomeMeeting({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.location,
  });

  final Object? id;
  final String title;
  final String date;
  final String time;
  final String location;

  factory HomeMeeting.fromJson(Map<String, dynamic> json) => HomeMeeting(
    id: json['id'],
    title: (json['title'] as String?) ?? 'Хурал',
    date: (json['date'] as String?) ?? '',
    time: (json['time'] as String?) ?? '',
    location: (json['location'] as String?) ?? '',
  );
}

int _intValue(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
num _numValue(Object? value) =>
    value is num ? value : num.tryParse('$value') ?? 0;
