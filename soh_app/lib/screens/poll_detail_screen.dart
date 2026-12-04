import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../services/api_client.dart';
import '../services/poll_service.dart';
import '../theme/app_theme.dart';
import 'complaints_screen.dart' show formatComplaintDate;
import 'polls_screen.dart' show PollStatusChip;

/// Санал асуулга бөглөх / хариулсан төлөв / хаагдсаны дараах үр дүн.
class PollDetailScreen extends StatefulWidget {
  const PollDetailScreen({
    required this.service,
    required this.pollId,
    super.key,
  });

  final PollService service;
  final int pollId;

  @override
  State<PollDetailScreen> createState() => _PollDetailScreenState();
}

class _PollDetailScreenState extends State<PollDetailScreen> {
  Poll? _poll;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  /// questionId → сонгосон optionId-ууд
  final Map<int, Set<int>> _choices = {};

  /// questionId → текст хариулт
  final Map<int, TextEditingController> _texts = {};

  /// questionId → алдааны мессеж
  Map<int, String> _questionErrors = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final controller in _texts.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final poll = await widget.service.get(widget.pollId);
      if (!mounted) return;
      setState(() {
        _poll = poll;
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

  TextEditingController _textFor(int questionId) =>
      _texts.putIfAbsent(questionId, TextEditingController.new);

  void _toggle(PollQuestion question, int optionId) {
    setState(() {
      final selected = _choices.putIfAbsent(question.id, () => <int>{});
      if (question.type == 'single') {
        selected
          ..clear()
          ..add(optionId);
      } else if (!selected.remove(optionId)) {
        selected.add(optionId);
      }
      _questionErrors = Map.of(_questionErrors)..remove(question.id);
    });
  }

  Future<void> _submit() async {
    final poll = _poll;
    if (poll == null || _submitting) return;

    // Заавал асуултуудыг илгээхээс өмнө шалгана
    final errors = <int, String>{};
    final answers = <PollAnswer>[];
    for (final q in poll.questions) {
      if (q.isChoice) {
        final selected = _choices[q.id] ?? const <int>{};
        if (selected.isEmpty) {
          if (q.required) errors[q.id] = 'Заавал хариулна';
          continue;
        }
        answers.add(PollAnswer(questionId: q.id, optionIds: selected.toList()));
      } else {
        final text = _texts[q.id]?.text.trim() ?? '';
        if (text.isEmpty) {
          if (q.required) errors[q.id] = 'Заавал хариулна';
          continue;
        }
        answers.add(PollAnswer(questionId: q.id, text: text));
      }
    }
    if (errors.isEmpty && answers.isEmpty) {
      _showMessage('Дор хаяж нэг асуултад хариулна уу.');
      return;
    }
    setState(() => _questionErrors = errors);
    if (errors.isNotEmpty) {
      _showMessage('Заавал асуултуудад хариулна уу.');
      return;
    }

    setState(() => _submitting = true);
    try {
      final updated = await widget.service.vote(poll.id, answers);
      if (!mounted) return;
      // Сонголтыг арилгахгүй: хариулсан төлөвт өөрийн сонголтоо харна
      setState(() => _poll = updated);
      _showMessage('Хариулт илгээгдлээ. Баярлалаа!');
    } on ApiException catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (_) {
      if (mounted) _showMessage('Илгээж чадсангүй. Дахин оролдоно уу.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Санал асуулга')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final poll = _poll;
    if (poll == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error ?? 'Санал асуулга олдсонгүй.',
                textAlign: TextAlign.center,
              ),
              TextButton(
                onPressed: () {
                  setState(() => _loading = true);
                  _load();
                },
                child: const Text('Дахин оролдох'),
              ),
            ],
          ),
        ),
      );
    }

    final canRespond = poll.canRespond;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
      children: [
        _Header(poll: poll),
        const SizedBox(height: 12),
        if (!canRespond) ...[_Notice(poll: poll), const SizedBox(height: 12)],
        for (var i = 0; i < poll.questions.length; i++) ...[
          _QuestionCard(
            index: i + 1,
            question: poll.questions[i],
            editable: canRespond && !_submitting,
            showResults: poll.isClosed,
            selected: _choices[poll.questions[i].id] ?? const <int>{},
            controller:
                poll.questions[i].isChoice
                    ? null
                    : _textFor(poll.questions[i].id),
            error: _questionErrors[poll.questions[i].id],
            onToggle: (optionId) => _toggle(poll.questions[i], optionId),
            onTextChanged:
                () => setState(
                  () =>
                      _questionErrors = Map.of(_questionErrors)
                        ..remove(poll.questions[i].id),
                ),
          ),
          const SizedBox(height: 10),
        ],
        if (canRespond) ...[
          const SizedBox(height: 6),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: _submitting ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon:
                  _submitting
                      ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                      : const Icon(Icons.send_rounded),
              label: const Text('Хариулт илгээх'),
            ),
          ),
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.poll});

  final Poll poll;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                poll.title,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            PollStatusChip(poll: poll),
          ],
        ),
        if (poll.description?.isNotEmpty == true) ...[
          const SizedBox(height: 8),
          Text(
            poll.description!,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
        if (poll.endsAt != null) ...[
          const SizedBox(height: 10),
          Text(
            '${poll.isClosed ? 'Дууссан' : 'Дуусах'}: ${formatComplaintDate(poll.endsAt)}',
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
        if (poll.isClosed && poll.responseCount != null) ...[
          const SizedBox(height: 4),
          Text(
            'Нийт ${poll.responseCount} хүн хариулсан',
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ],
    ),
  );
}

/// Яагаад бөглөх боломжгүйг тайлбарлана
class _Notice extends StatelessWidget {
  const _Notice({required this.poll});

  final Poll poll;

  @override
  Widget build(BuildContext context) {
    final (icon, text, color) =
        poll.isClosed
            ? (
              Icons.bar_chart_rounded,
              'Санал асуулга хаагдсан. Доор үр дүн харагдаж байна.',
              AppColors.muted,
            )
            : poll.myResponded
            ? (
              Icons.check_circle_outline_rounded,
              'Та хариултаа илгээсэн. Үр дүн санал асуулга хаагдсаны дараа харагдана.',
              AppColors.green,
            )
            : (
              Icons.schedule_rounded,
              'Санал асуулга ${formatComplaintDate(poll.startsAt)}-с эхэлнэ.',
              AppColors.blue,
            );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(color: color, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.index,
    required this.question,
    required this.editable,
    required this.showResults,
    required this.selected,
    required this.onToggle,
    required this.onTextChanged,
    this.controller,
    this.error,
  });

  final int index;
  final PollQuestion question;
  final bool editable;
  final bool showResults;
  final Set<int> selected;
  final TextEditingController? controller;
  final String? error;
  final ValueChanged<int> onToggle;
  final VoidCallback onTextChanged;

  @override
  Widget build(BuildContext context) {
    final hint = switch (question.type) {
      'single' => 'Нэгийг сонгоно',
      'multiple' => 'Хэд хэдийг сонгож болно',
      _ => null,
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: error != null ? AppColors.red : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: '$index. ${question.title}',
              children: [
                if (question.required)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppColors.red),
                  ),
              ],
            ),
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (hint != null && editable) ...[
            const SizedBox(height: 2),
            Text(
              hint,
              style: const TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
          const SizedBox(height: 8),
          if (question.isChoice)
            for (final option in question.options)
              showResults
                  ? _ResultBar(option: option)
                  : _OptionTile(
                    option: option,
                    multiple: question.type == 'multiple',
                    selected: selected.contains(option.id),
                    enabled: editable,
                    onTap: () => onToggle(option.id),
                  )
          else if (showResults)
            const Text(
              'Нээлттэй хариултыг СӨХ-ийн удирдлага харна.',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            )
          else if (editable)
            TextField(
              controller: controller,
              maxLength: question.maxLength,
              minLines: question.type == 'long' ? 3 : 1,
              maxLines: question.type == 'long' ? 6 : 1,
              onChanged: (_) => onTextChanged(),
              decoration: const InputDecoration(hintText: 'Хариултаа бичнэ үү'),
            )
          else
            const Text(
              'Нээлттэй хариулт',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          if (error != null) ...[
            const SizedBox(height: 4),
            Text(
              error!,
              style: const TextStyle(color: AppColors.red, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.multiple,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final PollOption option;
  final bool multiple;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon =
        multiple
            ? (selected
                ? Icons.check_box_rounded
                : Icons.check_box_outline_blank_rounded)
            : (selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_unchecked_rounded);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Material(
        color: selected ? const Color(0xFFF3EEFA) : const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? AppColors.purple : AppColors.muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    option.text,
                    style: const TextStyle(color: AppColors.ink, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Хаагдсан санал асуулгын сонголтын үр дүн
class _ResultBar extends StatelessWidget {
  const _ResultBar({required this.option});

  final PollOption option;

  @override
  Widget build(BuildContext context) {
    final percent = option.percent ?? 0;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  option.text,
                  style: const TextStyle(color: AppColors.ink, fontSize: 13),
                ),
              ),
              Text(
                '${option.votes ?? 0} · ${percent.toStringAsFixed(percent % 1 == 0 ? 0 : 1)}%',
                style: const TextStyle(color: AppColors.muted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (percent / 100).clamp(0, 1).toDouble(),
              minHeight: 6,
              color: AppColors.purple,
              backgroundColor: const Color(0xFFF0EDF5),
            ),
          ),
        ],
      ),
    );
  }
}
