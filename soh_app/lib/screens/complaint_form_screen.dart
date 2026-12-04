import 'package:flutter/material.dart';

import '../models/complaint.dart';
import '../services/api_client.dart';
import '../services/complaint_service.dart';
import '../theme/app_theme.dart';

/// Санал гомдол / засварын хүсэлт илгээх. Илгээсэн хүсэлт админ вебийн
/// "Санал гомдол" хуудсанд очно. Амжилттай бол үүссэн хүсэлтийг буцаана.
class ComplaintFormScreen extends StatefulWidget {
  const ComplaintFormScreen({required this.service, super.key});

  final ComplaintService service;

  @override
  State<ComplaintFormScreen> createState() => _ComplaintFormScreenState();
}

class _ComplaintFormScreenState extends State<ComplaintFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _content = TextEditingController();

  String _type = 'complaint';
  int? _categoryId;
  List<ComplaintCategory> _categories = const [];
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await widget.service.categories();
      if (mounted) setState(() => _categories = categories);
    } catch (_) {
      // Ангилалгүйгээр илгээж болно
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final created = await widget.service.create(
        type: _type,
        title: _title.text,
        content: _content.text,
        categoryId: _categoryId,
      );
      if (mounted) Navigator.of(context).pop(created);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Илгээж чадсангүй. Дахин оролдоно уу.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Шинэ хүсэлт')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
          children: [
            const _Label('Төрөл'),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'complaint',
                  icon: Icon(Icons.forum_outlined),
                  label: Text('Санал гомдол'),
                ),
                ButtonSegment(
                  value: 'maintenance',
                  icon: Icon(Icons.build_outlined),
                  label: Text('Засварын хүсэлт'),
                ),
              ],
              selected: {_type},
              onSelectionChanged:
                  _sending ? null : (value) => setState(() => _type = value.first),
            ),
            const SizedBox(height: 18),
            if (_categories.isNotEmpty) ...[
              const _Label('Ангилал'),
              DropdownButtonFormField<int?>(
                value: _categoryId,
                decoration: _decoration('Ангилал сонгох (заавал биш)'),
                items: [
                  const DropdownMenuItem<int?>(value: null, child: Text('Сонгоогүй')),
                  for (final category in _categories)
                    DropdownMenuItem<int?>(value: category.id, child: Text(category.name)),
                ],
                onChanged: _sending ? null : (value) => setState(() => _categoryId = value),
              ),
              const SizedBox(height: 18),
            ],
            const _Label('Гарчиг'),
            TextFormField(
              controller: _title,
              enabled: !_sending,
              maxLength: 200,
              textInputAction: TextInputAction.next,
              decoration: _decoration(
                _type == 'maintenance'
                    ? 'Жишээ: 3-р давхрын гэрэл асахгүй байна'
                    : 'Жишээ: Хогийн сав дүүрсэн хэвээр',
              ),
              validator:
                  (value) =>
                      (value ?? '').trim().isEmpty ? 'Гарчиг оруулна уу' : null,
            ),
            const SizedBox(height: 6),
            const _Label('Дэлгэрэнгүй'),
            TextFormField(
              controller: _content,
              enabled: !_sending,
              minLines: 5,
              maxLines: 10,
              maxLength: 5000,
              decoration: _decoration('Асуудлыг хаана, хэзээнээс, ямар байдалтай байгааг бичнэ үү.'),
              validator:
                  (value) =>
                      (value ?? '').trim().isEmpty ? 'Дэлгэрэнгүй бичнэ үү' : null,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDF1F1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(color: AppColors.red, fontSize: 12),
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _sending ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon:
                  _sending
                      ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                      : const Icon(Icons.send_rounded),
              label: Text(_sending ? 'Илгээж байна...' : 'СӨХ-д илгээх'),
            ),
            const SizedBox(height: 10),
            const Text(
              'СӨХ-ийн удирдлага хариу бичих эсвэл төлөв өөрчлөхөд танд мэдэгдэл ирнэ.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.muted, fontSize: 13),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border),
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 2),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.ink,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
