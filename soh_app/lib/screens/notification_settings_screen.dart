import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../services/api_client.dart';
import '../services/notification_api.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

/// Мэдэгдлийн тохиргоо. Унтраасан ангиллын мэдэгдэл утсан дээр гарахгүй,
/// харин апп доторх жагсаалтад хадгалагдана.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({
    required this.api,
    required this.notifications,
    super.key,
  });

  final NotificationApi api;
  final NotificationService notifications;

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  NotificationSettings? _settings;
  bool _saving = false;
  bool _permissionGranted = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        widget.api.getSettings(),
        widget.notifications.isPermissionGranted(),
      ]);
      if (!mounted) return;
      setState(() {
        _settings = results[0] as NotificationSettings;
        _permissionGranted = results[1] as bool;
        _error = null;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Тохиргоо ачаалж чадсангүй.');
    }
  }

  Future<void> _update(NotificationSettings next) async {
    final previous = _settings;
    setState(() {
      _settings = next;
      _saving = true;
    });
    try {
      final saved = await widget.api.saveSettings(next);
      if (mounted) setState(() => _settings = saved);
    } catch (error) {
      if (!mounted) return;
      setState(() => _settings = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException ? error.message : 'Хадгалж чадсангүй.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _requestPermission() async {
    final granted = await widget.notifications.requestPermission();
    if (mounted) setState(() => _permissionGranted = granted);
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Мэдэгдлийн тохиргоо'),
        bottom:
            _saving
                ? const PreferredSize(
                  preferredSize: Size.fromHeight(2),
                  child: LinearProgressIndicator(minHeight: 2),
                )
                : null,
      ),
      body:
          settings == null
              ? Center(
                child:
                    _error == null
                        ? const CircularProgressIndicator()
                        : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_error!),
                            TextButton(
                              onPressed: _load,
                              child: const Text('Дахин оролдох'),
                            ),
                          ],
                        ),
              )
              : ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
                children: [
                  if (!_permissionGranted) ...[
                    _PermissionBanner(onRequest: _requestPermission),
                    const SizedBox(height: 14),
                  ],
                  _Card(
                    children: [
                      SwitchListTile(
                        title: const Text('Бүх мэдэгдэл'),
                        subtitle: const Text(
                          'Унтраавал утсан дээр мэдэгдэл гарахгүй',
                        ),
                        value: settings.pushEnabled,
                        onChanged:
                            (value) =>
                                _update(settings.copyWith(pushEnabled: value)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(4, 0, 4, 8),
                    child: Text(
                      'АНГИЛАЛ',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  _Card(
                    children: [
                      _CategorySwitch(
                        title: 'Зарлал',
                        icon: Icons.campaign_outlined,
                        value: settings.announcements,
                        enabled: settings.pushEnabled,
                        onChanged:
                            (value) => _update(
                              settings.copyWith(announcements: value),
                            ),
                      ),
                      _CategorySwitch(
                        title: 'Хурал',
                        icon: Icons.event_outlined,
                        value: settings.meetings,
                        enabled: settings.pushEnabled,
                        onChanged:
                            (value) =>
                                _update(settings.copyWith(meetings: value)),
                      ),
                      _CategorySwitch(
                        title: 'Санал асуулга',
                        icon: Icons.how_to_vote_outlined,
                        value: settings.polls,
                        enabled: settings.pushEnabled,
                        onChanged:
                            (value) => _update(settings.copyWith(polls: value)),
                      ),
                      _CategorySwitch(
                        title: 'Санал гомдлын хариу',
                        icon: Icons.forum_outlined,
                        value: settings.complaints,
                        enabled: settings.pushEnabled,
                        onChanged:
                            (value) =>
                                _update(settings.copyWith(complaints: value)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'Унтраасан ангиллын мэдэгдэл "Мэдэгдэл" жагсаалтад хадгалагдсаар байна.',
                      style: TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                  ),
                ],
              ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }
}

class _CategorySwitch extends StatelessWidget {
  const _CategorySwitch({
    required this.title,
    required this.icon,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final IconData icon;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon, color: enabled ? AppColors.blue : AppColors.muted),
      title: Text(title),
      value: value,
      // "Бүх мэдэгдэл" унтраалттай үед ангиллыг солих боломжгүй
      onChanged: enabled ? onChanged : null,
    );
  }
}

class _PermissionBanner extends StatelessWidget {
  const _PermissionBanner({required this.onRequest});

  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_off_outlined, color: AppColors.orange),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Утасны тохиргоонд мэдэгдэл хаалттай байна. Мэдэгдэл авахын тулд зөвшөөрнө үү.',
              style: TextStyle(color: AppColors.ink, fontSize: 12),
            ),
          ),
          TextButton(onPressed: onRequest, child: const Text('Зөвшөөрөх')),
        ],
      ),
    );
  }
}
