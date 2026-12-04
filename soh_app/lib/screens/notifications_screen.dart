import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../services/api_client.dart';
import '../services/complaint_service.dart';
import '../services/notification_api.dart';
import '../services/notification_service.dart';
import '../services/poll_service.dart';
import '../theme/app_theme.dart';
import 'complaint_detail_screen.dart';
import 'notification_settings_screen.dart';
import 'poll_detail_screen.dart';

/// Мэдэгдлийн жагсаалт. Системийн мэдэгдэл дээр дарахад энэ дэлгэц нээгдэнэ.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    required this.api,
    required this.notifications,
    this.complaints,
    this.polls,
    super.key,
  });

  final NotificationApi api;
  final NotificationService notifications;

  /// Өгсөн бол гомдлын хариуны мэдэгдэл дээр дарахад хүсэлтийн дэлгэрэнгүй нээгдэнэ
  final ComplaintService? complaints;

  /// Өгсөн бол санал асуулгын мэдэгдэл дээр дарахад бөглөх дэлгэц нээгдэнэ
  final PollService? polls;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final result = await widget.api.list(limit: 50);
      if (!mounted) return;
      setState(() {
        _items = result.items;
        _error = null;
      });
      widget.notifications.setUnreadCount(result.unreadCount);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Мэдэгдэл ачаалж чадсангүй. Дахин оролдоно уу.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Уншсан болгоод, гомдол / санал асуулгын мэдэгдэл бол тухайн зүйлийг нээнэ
  Future<void> _open(AppNotification item) async {
    _markRead(item);
    final complaints = widget.complaints;
    if (item.refType == 'complaint' && item.refId != null && complaints != null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder:
              (_) => ComplaintDetailScreen(
                service: complaints,
                complaintId: item.refId!,
              ),
        ),
      );
      return;
    }
    final polls = widget.polls;
    if (item.refType == 'poll' && item.refId != null && polls != null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PollDetailScreen(service: polls, pollId: item.refId!),
        ),
      );
    }
  }

  Future<void> _markRead(AppNotification item) async {
    if (item.read) return;
    setState(() {
      _items = [
        for (final n in _items) n.id == item.id ? n.copyWith(read: true) : n,
      ];
    });
    widget.notifications.setUnreadCount(
      (widget.notifications.unreadCount - 1).clamp(0, 1 << 30),
    );
    try {
      await widget.api.markRead(item.id);
    } catch (_) {
      // Дараагийн ачаалалтад серверийн төлөв гарна
    }
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (_) => NotificationSettingsScreen(
              api: widget.api,
              notifications: widget.notifications,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Мэдэгдэл'),
        actions: [
          IconButton(
            tooltip: 'Мэдэгдлийн тохиргоо',
            icon: const Icon(Icons.tune_rounded),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.brandBlue,
        onRefresh: _load,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _items.isEmpty) {
      return _Message(
        icon: Icons.cloud_off_rounded,
        title: _error!,
        action: TextButton(
          onPressed: () {
            setState(() => _loading = true);
            _load();
          },
          child: const Text('Дахин оролдох'),
        ),
      );
    }
    if (_items.isEmpty) {
      return const _Message(
        icon: Icons.notifications_none_rounded,
        title: 'Мэдэгдэл алга',
        subtitle: 'СӨХ-ийн зарлал, хурал, санал асуулга энд харагдана.',
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = _items[index];
        return _NotificationTile(item: item, onTap: () => _open(item));
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  static IconData _icon(String type) => switch (type) {
    'announcement_published' => Icons.campaign_outlined,
    'meeting_scheduled' => Icons.event_outlined,
    'poll_published' => Icons.how_to_vote_outlined,
    'complaint_status' || 'complaint_reply' => Icons.forum_outlined,
    _ => Icons.notifications_none_rounded,
  };

  static String _timeAgo(DateTime? time) {
    if (time == null) return '';
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Дөнгөж сая';
    if (diff.inMinutes < 60) return '${diff.inMinutes} минутын өмнө';
    if (diff.inHours < 24) return '${diff.inHours} цагийн өмнө';
    if (diff.inDays == 1) return 'Өчигдөр';
    return '${time.year}.${time.month.toString().padLeft(2, '0')}.${time.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.read ? Colors.white : const Color(0xFFF0F5FC),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDF3FC),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_icon(item.type), color: AppColors.blue, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 13,
                        fontWeight: item.read ? FontWeight.w500 : FontWeight.w700,
                      ),
                    ),
                    if (item.message?.isNotEmpty == true) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.message!,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      _timeAgo(item.createdAt),
                      style: const TextStyle(color: AppColors.muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              if (!item.read)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 4, left: 6),
                  decoration: const BoxDecoration(
                    color: AppColors.brandBlue,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    // RefreshIndicator ажиллахын тулд гүйлгэх боломжтой байна
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(30, 120, 30, 30),
      children: [
        Icon(icon, size: 42, color: AppColors.muted),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ],
        if (action != null) ...[const SizedBox(height: 10), Center(child: action)],
      ],
    );
  }
}
