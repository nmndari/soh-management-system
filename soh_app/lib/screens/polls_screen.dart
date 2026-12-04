import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../services/api_client.dart';
import '../services/poll_service.dart';
import '../theme/app_theme.dart';
import 'complaints_screen.dart' show formatComplaintDate;
import 'poll_detail_screen.dart';

/// Миний орцонд зарлагдсан санал асуулгууд.
class PollsScreen extends StatefulWidget {
  const PollsScreen({required this.service, super.key});

  final PollService service;

  @override
  State<PollsScreen> createState() => _PollsScreenState();
}

class _PollsScreenState extends State<PollsScreen> {
  List<Poll> _items = const [];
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
      if (mounted) setState(() => _error = 'Санал асуулгыг ачаалж чадсангүй.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(Poll poll) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (_) => PollDetailScreen(service: widget.service, pollId: poll.id),
      ),
    );
    // Хариулсны дараа төлөв өөрчлөгдөнө
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Санал асуулга')),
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
        icon: Icons.how_to_vote_outlined,
        title: 'Санал асуулга алга',
        subtitle: 'СӨХ санал асуулга зарлахад энд харагдаж, мэдэгдэл ирнэ.',
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = _items[index];
        return _PollTile(item: item, onTap: () => _open(item));
      },
    );
  }
}

class _PollTile extends StatelessWidget {
  const _PollTile({required this.item, required this.onTap});

  final Poll item;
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
            border: Border.all(
              color: item.canRespond ? AppColors.purple : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.how_to_vote_outlined,
                    size: 16,
                    color: AppColors.purple,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${item.questions.length} асуулт',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  PollStatusChip(poll: item),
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
              if (item.description?.isNotEmpty == true) ...[
                const SizedBox(height: 4),
                Text(
                  item.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
              if (item.endsAt != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${item.isClosed ? 'Дууссан' : 'Дуусах'}: ${formatComplaintDate(item.endsAt)}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 10),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Санал асуулгын төлвийн тэмдэг
class PollStatusChip extends StatelessWidget {
  const PollStatusChip({required this.poll, super.key});

  final Poll poll;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) =
        poll.isClosed
            ? (const Color(0xFFF3F4F6), AppColors.muted)
            : poll.myResponded
            ? (const Color(0xFFEAF5EE), AppColors.green)
            : poll.notStarted
            ? (const Color(0xFFEDF3FC), AppColors.blue)
            : (const Color(0xFFF3EEFA), AppColors.purple);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        poll.statusLabel,
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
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
        if (action != null) ...[
          const SizedBox(height: 10),
          Center(child: action),
        ],
      ],
    );
  }
}
