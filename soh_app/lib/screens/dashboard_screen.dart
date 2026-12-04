import 'package:flutter/material.dart';

import '../models/resident_home.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/complaint_service.dart';
import '../services/notification_service.dart';
import '../services/poll_service.dart';
import 'complaints_screen.dart';
import 'polls_screen.dart';
import '../services/resident_profile_service.dart';
import '../services/session_store.dart';
import 'resident_profile_screen.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.session,
    required this.api,
    required this.auth,
    this.notifications,
    this.onOpenNotifications,
    super.key,
  });

  final SessionStore session;
  final ApiClient api;
  final AuthService auth;

  /// Уншаагүй мэдэгдлийн тоо (хонхны тэмдэг)
  final NotificationService? notifications;
  final VoidCallback? onOpenNotifications;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  ResidentHome? _home;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHome();
  }

  /// Санал асуулгын жагсаалт; буцаж ирэхэд хариулаагүй тоо шинэчлэгдэнэ
  Future<void> _openPolls() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PollsScreen(service: PollService(widget.api)),
      ),
    );
    if (mounted) _loadHome(showInitialLoader: false);
  }

  Future<void> _loadHome({bool showInitialLoader = true}) async {
    if (widget.session.isMock) {
      if (mounted) {
        setState(() {
          _home = ResidentHome.demo(
            widget.session.resident ?? AuthService.mockResident,
          );
          _error = null;
          _loading = false;
        });
      }
      return;
    }

    if (showInitialLoader && _home == null && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final response = await widget.api.get('/app/home');
      final data = response['data'];
      if (data is! Map<String, dynamic>) {
        throw const ApiException('Нүүр хуудасны мэдээллийг уншиж чадсангүй.');
      }
      if (mounted) {
        final home = ResidentHome.fromJson(data);
        setState(() {
          _home = home;
          _error = null;
        });
        widget.notifications?.setUnreadCount(home.unreadCount);
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted)
        setState(
          () => _error = 'Мэдээлэл ачаалж чадсангүй. Дахин оролдоно уу.',
        );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signOut() => widget.auth.signOut();

  @override
  Widget build(BuildContext context) {
    final savedResident = widget.session.resident;
    final residentName =
        _home?.resident.displayName.isNotEmpty == true
            ? _home!.resident.displayName
            : savedResident?.displayName.isNotEmpty == true
            ? savedResident!.displayName
            : 'Оршин суугч';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.apartment_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'СӨХ MANAGER',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: .55,
              ),
            ),
            if (widget.session.isMock) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'ДЕМО',
                  style: TextStyle(
                    color: AppColors.orange,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .4,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (!widget.session.isMock &&
              widget.notifications != null &&
              widget.onOpenNotifications != null)
            AnimatedBuilder(
              animation: widget.notifications!,
              builder:
                  (context, _) => _NotificationBell(
                    count: widget.notifications!.unreadCount,
                    onPressed: () {
                      widget.onOpenNotifications!();
                    },
                  ),
            ),
          PopupMenuButton<String>(
            tooltip: 'Миний бүртгэл',
            onSelected: (value) {
              if (value == 'logout') {
                _signOut();
              } else if (value == 'profile') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder:
                        (_) => ResidentProfileScreen(
                          profileService: ResidentProfileService(widget.api),
                          authMethod: widget.session.authMethod,
                          unavailableMessage:
                              widget.session.isMock
                                  ? 'Бодит бүртгэлээр нэвтрэхэд профайлын мэдээлэл харагдана.'
                                  : null,
                        ),
                  ),
                );
              }
            },
            itemBuilder:
                (context) => [
                  PopupMenuItem<String>(
                    enabled: false,
                    child: Row(
                      children: [
                        _Avatar(name: residentName, size: 35),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                residentName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                savedResident?.phone ?? '',
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'profile',
                    child: Row(
                      children: [
                        Icon(Icons.person_outline_rounded, size: 18),
                        SizedBox(width: 10),
                        Text('Миний профайл'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(
                          Icons.logout_rounded,
                          size: 18,
                          color: AppColors.red,
                        ),
                        SizedBox(width: 10),
                        Text('Системээс гарах'),
                      ],
                    ),
                  ),
                ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _Avatar(name: residentName, size: 34),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.brandBlue,
        onRefresh: () => _loadHome(showInitialLoader: false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 30),
          children: [
            _Greeting(
              name: residentName,
              entrance: _home?.resident.entrance ?? savedResident?.entrance,
              apartment: _home?.resident.apartment ?? savedResident?.apartment,
            ),
            const SizedBox(height: 20),
            if (widget.session.isMock) ...[
              const _DemoBanner(),
              const SizedBox(height: 15),
            ],
            if (_error != null && _home != null) ...[
              _InlineError(message: _error!),
              const SizedBox(height: 15),
            ],
            if (_home == null && _loading) const _LoadingPanel(),
            if (_home == null && !_loading && _error != null)
              _RetryPanel(message: _error!, onRetry: _loadHome),
            if (_home != null) ...[
              _CurrentChargeCard(charge: _home!.currentCharge),
              const SizedBox(height: 14),
              // Уншаагүй тоо: мэдэгдлийн service шинэ мэдэгдэл ирэх бүрт шинэчилнэ
              widget.notifications == null
                  ? _QuickInfoRow(
                    pendingPolls: _home!.pendingPolls,
                    unreadCount: _home!.unreadCount,
                    onOpenPolls: widget.session.isMock ? null : _openPolls,
                    onOpenNotifications: widget.onOpenNotifications,
                  )
                  : AnimatedBuilder(
                    animation: widget.notifications!,
                    builder:
                        (context, _) => _QuickInfoRow(
                          pendingPolls: _home!.pendingPolls,
                          unreadCount: widget.notifications!.unreadCount,
                          onOpenPolls:
                              widget.session.isMock ? null : _openPolls,
                          onOpenNotifications: widget.onOpenNotifications,
                        ),
                  ),
              if (!widget.session.isMock) ...[
                const SizedBox(height: 12),
                _ComplaintsShortcut(
                  onTap:
                      () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder:
                              (_) => ComplaintsScreen(
                                service: ComplaintService(widget.api),
                              ),
                        ),
                      ),
                ),
              ],
              const SizedBox(height: 21),
              _AnnouncementsCard(items: _home!.latestAnnouncements),
              const SizedBox(height: 15),
              _NextMeetingCard(meeting: _home!.nextMeeting),
            ],
          ],
        ),
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: count > 0 ? 'Мэдэгдэл ($count уншаагүй)' : 'Мэдэгдэл',
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        backgroundColor: AppColors.red,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name, this.entrance, this.apartment});

  final String name;
  final int? entrance;
  final String? apartment;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final homeLabel =
        entrance == null
            ? ''
            : '$entrance-р орц${apartment == null || apartment!.isEmpty ? '' : ' · $apartment тоот'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'САЙН БАЙНА УУ, ${name.toUpperCase()}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.blue,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          homeLabel.isEmpty ? 'Тавтай морил' : homeLabel,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 23,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Таны СӨХ-ийн мэдээлэл нэг дор.',
          style: TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 13),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 15,
                color: AppColors.blue,
              ),
              const SizedBox(width: 8),
              Text(
                '${today.year} оны ${today.month}-р сарын ${today.day}',
                style: const TextStyle(color: Color(0xFF65758B), fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CurrentChargeCard extends StatelessWidget {
  const _CurrentChargeCard({required this.charge});

  final ResidentCharge? charge;

  @override
  Widget build(BuildContext context) {
    if (charge == null) {
      return _BaseCard(
        child: const Row(
          children: [
            _IconTile(
              icon: Icons.receipt_long_outlined,
              color: AppColors.blue,
              tint: Color(0xFFEDF3FC),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Сарын төлбөр',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Одоогоор нэхэмжлэл алга байна.',
                    style: TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final progress =
        charge!.amount <= 0
            ? 0.0
            : (charge!.paidAmount / charge!.amount).clamp(0.0, 1.0).toDouble();
    final status = _chargeStatus(charge!.status);
    final color = _chargeColor(charge!.status);
    final remaining = charge!.remaining;

    return _BaseCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Сарын төлбөр',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _StatusChip(
                label: status,
                color: color,
                background: color.withValues(alpha: .1),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _periodLabel(charge!.period),
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
          const SizedBox(height: 17),
          Text(
            _formatMoney(remaining),
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -.5,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Төлөх үлдэгдэл',
            style: TextStyle(color: AppColors.muted, fontSize: 11),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFFEFF2F6),
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Нийт ${_formatMoney(charge!.amount)}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 10),
                ),
              ),
              Text(
                'Төлсөн ${_formatMoney(charge!.paidAmount)}',
                style: const TextStyle(
                  color: AppColors.green,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (charge!.dueDate.isNotEmpty) ...[
            const SizedBox(height: 11),
            Row(
              children: [
                const Icon(
                  Icons.event_outlined,
                  color: AppColors.muted,
                  size: 14,
                ),
                const SizedBox(width: 5),
                Text(
                  'Төлөх хугацаа: ${_formatDate(charge!.dueDate)}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 10),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickInfoRow extends StatelessWidget {
  const _QuickInfoRow({
    required this.pendingPolls,
    required this.unreadCount,
    this.onOpenPolls,
    this.onOpenNotifications,
  });

  final int pendingPolls;
  final int unreadCount;
  final VoidCallback? onOpenPolls;
  final VoidCallback? onOpenNotifications;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _QuickInfoCard(
          icon: Icons.how_to_vote_outlined,
          tint: const Color(0xFFF3EEFA),
          color: AppColors.purple,
          value: '$pendingPolls',
          label: 'Хариулаагүй санал асуулга',
          onTap: onOpenPolls,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _QuickInfoCard(
          icon: Icons.notifications_none_rounded,
          tint: const Color(0xFFFFF3E9),
          color: AppColors.orange,
          value: '$unreadCount',
          label: 'Уншаагүй мэдэгдэл',
          onTap: onOpenNotifications,
        ),
      ),
    ],
  );
}

class _QuickInfoCard extends StatelessWidget {
  const _QuickInfoCard({
    required this.icon,
    required this.tint,
    required this.color,
    required this.value,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final Color tint;
  final Color color;
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: onTap,
      child: _card(),
    ),
  );

  Widget _card() => _BaseCard(
    padding: const EdgeInsets.all(13),
    child: Row(
      children: [
        _IconTile(icon: icon, color: color, tint: tint, size: 34),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 9,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _AnnouncementsCard extends StatelessWidget {
  const _AnnouncementsCard({required this.items});

  final List<HomeAnnouncement> items;

  @override
  Widget build(BuildContext context) => _SectionCard(
    title: 'Сүүлийн зарлал',
    subtitle: 'Таны орц болон бүх оршин суугчдад',
    icon: Icons.campaign_outlined,
    children:
        items.isEmpty
            ? const [_EmptySection(text: 'Одоогоор зарлал алга байна.')]
            : [
              for (var i = 0; i < items.length; i++) ...[
                _AnnouncementRow(item: items[i]),
                if (i < items.length - 1) const _SoftDivider(),
              ],
            ],
  );
}

class _AnnouncementRow extends StatelessWidget {
  const _AnnouncementRow({required this.item});

  final HomeAnnouncement item;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 11),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _IconTile(
          icon: Icons.campaign_outlined,
          color: AppColors.blue,
          tint: Color(0xFFEDF3FC),
          size: 36,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (item.category.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    _CategoryChip(label: item.category),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _formatDate(item.date),
                style: const TextStyle(color: AppColors.muted, fontSize: 10),
              ),
              if (item.preview.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  item.preview,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF5F6E82),
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _NextMeetingCard extends StatelessWidget {
  const _NextMeetingCard({required this.meeting});

  final HomeMeeting? meeting;

  @override
  Widget build(BuildContext context) => _SectionCard(
    title: 'Удахгүй болох хурал',
    subtitle: 'Таны орцод эсвэл бүх оршин суугчдад',
    icon: Icons.calendar_month_outlined,
    children: [
      if (meeting == null)
        const _EmptySection(text: 'Одоогоор товлосон хурал алга байна.')
      else
        _MeetingRow(meeting: meeting!),
    ],
  );
}

class _MeetingRow extends StatelessWidget {
  const _MeetingRow({required this.meeting});

  final HomeMeeting meeting;

  @override
  Widget build(BuildContext context) {
    final dateParts = meeting.date.split('-');
    final day = dateParts.length == 3 ? dateParts[2] : '—';
    final month =
        dateParts.length == 3
            ? _monthName(int.tryParse(dateParts[1]) ?? 0)
            : '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF3FA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day,
                  style: const TextStyle(
                    color: AppColors.brandBlue,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  month,
                  style: const TextStyle(
                    color: AppColors.blue,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meeting.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                _MeetingDetail(
                  icon: Icons.access_time_rounded,
                  text: meeting.time,
                ),
                if (meeting.location.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  _MeetingDetail(
                    icon: Icons.location_on_outlined,
                    text: meeting.location,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MeetingDetail extends StatelessWidget {
  const _MeetingDetail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 13, color: AppColors.muted),
      const SizedBox(width: 5),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.muted, fontSize: 10),
        ),
      ),
    ],
  );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.children,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => _BaseCard(
    padding: const EdgeInsets.fromLTRB(15, 15, 15, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Icon(icon, color: const Color(0xFF9AA7B8), size: 19),
          ],
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );
}

/// Санал гомдол, засварын хүсэлт илгээх хэсэг рүү орох карт
class _ComplaintsShortcut extends StatelessWidget {
  const _ComplaintsShortcut({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: onTap,
      child: const _BaseCard(
        padding: EdgeInsets.all(13),
        child: Row(
          children: [
            _IconTile(
              icon: Icons.forum_outlined,
              color: AppColors.green,
              tint: Color(0xFFEAF5EE),
              size: 34,
            ),
            SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Санал гомдол, засварын хүсэлт',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'СӨХ-д илгээх, хариуг харах',
                    style: TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    ),
  );
}

class _BaseCard extends StatelessWidget {
  const _BaseCard({
    required this.child,
    this.padding = const EdgeInsets.all(15),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: AppColors.border),
    ),
    child: child,
  );
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    required this.icon,
    required this.color,
    required this.tint,
    this.size = 38,
  });

  final IconData icon;
  final Color color;
  final Color tint;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: tint,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(icon, size: size * .53, color: color),
  );
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFFEEF3FA),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: AppColors.blue, fontSize: 9),
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w600),
    ),
  );
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 18),
    child: Center(
      child: Text(
        text,
        style: const TextStyle(color: AppColors.muted, fontSize: 11),
      ),
    ),
  );
}

class _SoftDivider extends StatelessWidget {
  const _SoftDivider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, color: Color(0xFFF0F2F6));
}

class _LoadingPanel extends StatelessWidget {
  const _LoadingPanel();

  @override
  Widget build(BuildContext context) => const _BaseCard(
    child: SizedBox(
      height: 170,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(strokeWidth: 2.4),
            SizedBox(height: 13),
            Text(
              'Мэдээлэл ачаалж байна…',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    ),
  );
}

class _RetryPanel extends StatelessWidget {
  const _RetryPanel({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => _BaseCard(
    child: Column(
      children: [
        const Icon(Icons.cloud_off_outlined, color: AppColors.muted, size: 30),
        const SizedBox(height: 10),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 12,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 17),
          label: const Text('Дахин оролдох'),
        ),
      ],
    ),
  );
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF1F1),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Text(
      message,
      style: const TextStyle(color: AppColors.red, fontSize: 11, height: 1.4),
    ),
  );
}

class _DemoBanner extends StatelessWidget {
  const _DemoBanner();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF7E9),
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: const Color(0xFFF1E0BF)),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.science_outlined, color: AppColors.orange, size: 17),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Демо горим: жишээ мэдээлэл харуулж байна. Серверийн бодит мэдээлэл биш.',
            style: TextStyle(
              color: Color(0xFF795A2D),
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: const Color(0xFFDCE8F7),
    child: Text(
      name.isEmpty ? 'С' : name.substring(0, 1).toUpperCase(),
      style: const TextStyle(
        color: AppColors.brandBlue,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

String _formatMoney(num amount) {
  final digits = amount.round().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '$grouped ₮';
}

String _formatDate(String date) => date.replaceAll('-', '.');

String _periodLabel(String period) {
  final parts = period.split('-');
  return parts.length == 2
      ? '${parts[0]} оны ${int.tryParse(parts[1]) ?? parts[1]}-р сар'
      : period;
}

String _monthName(int month) {
  const months = [
    '',
    'ЯНВ',
    'ФЕВ',
    'МАР',
    'АПР',
    'МАЙ',
    'ИЮН',
    'ИЮЛ',
    'АВГ',
    'СЕП',
    'ОКТ',
    'НОЯ',
    'ДЕК',
  ];
  return month > 0 && month < months.length ? months[month] : '';
}

String _chargeStatus(String code) => switch (code) {
  'paid' => 'Төлсөн',
  'partial' => 'Хэсэгчлэн төлсөн',
  'no_charge' => 'Нэхэмжлэлгүй',
  _ => 'Төлөөгүй',
};

Color _chargeColor(String code) =>
    code == 'paid'
        ? AppColors.green
        : code == 'partial'
        ? AppColors.orange
        : AppColors.red;
