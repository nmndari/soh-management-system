import 'package:flutter/material.dart';

import '../models/complaint.dart';
import '../services/api_client.dart';
import '../services/complaint_service.dart';
import '../theme/app_theme.dart';
import 'complaint_detail_screen.dart';
import 'complaint_form_screen.dart';

/// Миний илгээсэн санал гомдол, засварын хүсэлтүүд.
class ComplaintsScreen extends StatefulWidget {
  const ComplaintsScreen({required this.service, super.key});

  final ComplaintService service;

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  List<Complaint> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await widget.service.list();
      if (!mounted) return;
      setState(() {
        _items = items;
        _error = null;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Хүсэлтүүдийг ачаалж чадсангүй.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm() async {
    final created = await Navigator.of(context).push<Complaint>(
      MaterialPageRoute(
        builder: (_) => ComplaintFormScreen(service: widget.service),
      ),
    );
    if (created == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Илгээлээ. СӨХ хариу өгөхөд мэдэгдэл ирнэ.')),
    );
    await _load();
  }

  Future<void> _openDetail(Complaint item) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (_) => ComplaintDetailScreen(
              service: widget.service,
              complaintId: item.id,
            ),
      ),
    );
    // Хариу уншсаны дараа төлөв шинэчлэгдсэн байж болно
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Санал гомдол')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        backgroundColor: AppColors.brandBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Шинэ хүсэлт'),
      ),
      body: RefreshIndicator(
        color: AppColors.brandBlue,
        onRefresh: _load,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null && _items.isEmpty) {
      return _EmptyState(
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
      return const _EmptyState(
        icon: Icons.forum_outlined,
        title: 'Хүсэлт илгээгээгүй байна',
        subtitle:
            'Байртай холбоотой асуудал, санал гомдлоо "Шинэ хүсэлт" товчоор СӨХ-д илгээнэ үү.',
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = _items[index];
        return _ComplaintTile(item: item, onTap: () => _openDetail(item));
      },
    );
  }
}

class _ComplaintTile extends StatelessWidget {
  const _ComplaintTile({required this.item, required this.onTap});

  final Complaint item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    item.type == 'maintenance'
                        ? Icons.build_outlined
                        : Icons.forum_outlined,
                    size: 16,
                    color: AppColors.blue,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      [item.typeLabel, if (item.category != null) item.category!]
                          .join(' · '),
                      style: const TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                  ),
                  ComplaintStatusChip(status: item.status, label: item.statusLabel),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.title,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    formatComplaintDate(item.createdAt),
                    style: const TextStyle(color: AppColors.muted, fontSize: 10),
                  ),
                  const Spacer(),
                  if (item.replyCount > 0) ...[
                    const Icon(
                      Icons.mark_chat_read_outlined,
                      size: 14,
                      color: AppColors.green,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${item.replyCount} хариу',
                      style: const TextStyle(color: AppColors.green, fontSize: 11),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Төлвийн тэмдэг (жагсаалт, дэлгэрэнгүй хоёуланд)
class ComplaintStatusChip extends StatelessWidget {
  const ComplaintStatusChip({required this.status, required this.label, super.key});

  final String status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      'new' => (const Color(0xFFFFF3E8), const Color(0xFFC48643)),
      'in_progress' => (const Color(0xFFEDF3FC), AppColors.blue),
      'resolved' => (const Color(0xFFEAF5EE), AppColors.green),
      _ => (const Color(0xFFF3F4F6), AppColors.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: foreground, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }
}

String formatComplaintDate(DateTime? time) {
  if (time == null) return '';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${time.year}.${two(time.month)}.${two(time.day)} ${two(time.hour)}:${two(time.minute)}';
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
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
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(30, 110, 30, 30),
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
