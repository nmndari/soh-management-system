import 'package:flutter/material.dart';

import '../models/complaint.dart';
import '../services/api_client.dart';
import '../services/complaint_service.dart';
import '../theme/app_theme.dart';
import 'complaints_screen.dart';

/// Хүсэлтийн дэлгэрэнгүй, СӨХ-ийн хариу.
class ComplaintDetailScreen extends StatefulWidget {
  const ComplaintDetailScreen({
    required this.service,
    required this.complaintId,
    super.key,
  });

  final ComplaintService service;
  final int complaintId;

  @override
  State<ComplaintDetailScreen> createState() => _ComplaintDetailScreenState();
}

class _ComplaintDetailScreenState extends State<ComplaintDetailScreen> {
  Complaint? _complaint;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final complaint = await widget.service.get(widget.complaintId);
      if (mounted) {
        setState(() {
          _complaint = complaint;
          _error = null;
        });
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Мэдээлэл ачаалж чадсангүй.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final complaint = _complaint;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(complaint?.typeLabel ?? 'Хүсэлт')),
      body:
          complaint == null
              ? Center(
                child:
                    _error == null
                        ? const CircularProgressIndicator()
                        : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_error!),
                            TextButton(onPressed: _load, child: const Text('Дахин оролдох')),
                          ],
                        ),
              )
              : RefreshIndicator(
                color: AppColors.brandBlue,
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
                  children: [
                    _Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  complaint.category ?? 'Ангилалгүй',
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              ComplaintStatusChip(
                                status: complaint.status,
                                label: complaint.statusLabel,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            complaint.title,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            complaint.content,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Илгээсэн: ${formatComplaintDate(complaint.createdAt)}',
                            style: const TextStyle(color: AppColors.muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'СӨХ-ИЙН ХАРИУ (${complaint.replies.length})',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (complaint.replies.isEmpty)
                      const _Card(
                        child: Text(
                          'Одоогоор хариу ирээгүй байна. Хариу ирэхэд танд мэдэгдэл очно.',
                          style: TextStyle(color: AppColors.muted, fontSize: 12),
                        ),
                      ),
                    for (final reply in complaint.replies) ...[
                      _ReplyBubble(reply: reply),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
    );
  }
}

class _ReplyBubble extends StatelessWidget {
  const _ReplyBubble({required this.reply});

  final ComplaintReply reply;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: reply.fromAdmin ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: reply.fromAdmin ? const Color(0xFFEDF3FC) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reply.message,
              style: const TextStyle(color: AppColors.ink, fontSize: 13, height: 1.45),
            ),
            const SizedBox(height: 6),
            Text(
              '${reply.fromAdmin ? 'СӨХ' : 'Та'}${reply.authorName != null ? ' · ${reply.authorName}' : ''} · ${formatComplaintDate(reply.createdAt)}',
              style: const TextStyle(color: AppColors.muted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: child,
  );
}
