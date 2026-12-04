import '../models/app_notification.dart';
import 'api_client.dart';

/// Оршин суугчийн мэдэгдлийн backend API.
class NotificationApi {
  NotificationApi(this._api);

  final ApiClient _api;

  /// [afterId]: зөвхөн энэ id-аас шинэ. [alertOnly]: тохиргоогоор утсан дээр
  /// гаргахыг зөвшөөрсөн мэдэгдэл л. unreadCount нь бүх уншаагүй мэдэгдлийн тоо.
  Future<({List<AppNotification> items, int unreadCount})> list({
    int limit = 20,
    int? afterId,
    bool alertOnly = false,
  }) async {
    final query = <String>[
      'limit=$limit',
      if (afterId != null) 'afterId=$afterId',
      if (alertOnly) 'alertOnly=true',
    ].join('&');
    final response = await _api.get('/app/notifications?$query');
    final data = response['data'];
    final meta = response['meta'];
    final items =
        data is List
            ? data
                .whereType<Map<String, dynamic>>()
                .map(AppNotification.fromJson)
                .toList()
            : <AppNotification>[];
    final unread =
        meta is Map<String, dynamic> && meta['unreadCount'] is int
            ? meta['unreadCount'] as int
            : items.where((item) => !item.read).length;
    return (items: items, unreadCount: unread);
  }

  Future<void> markRead(int id) => _api.patch('/app/notifications/$id/read');

  Future<NotificationSettings> getSettings() async {
    final response = await _api.get('/app/notification-settings');
    final data = response['data'];
    return data is Map<String, dynamic>
        ? NotificationSettings.fromJson(data)
        : const NotificationSettings();
  }

  Future<NotificationSettings> saveSettings(NotificationSettings settings) async {
    final response = await _api.put(
      '/app/notification-settings',
      body: settings.toJson(),
    );
    final data = response['data'];
    return data is Map<String, dynamic>
        ? NotificationSettings.fromJson(data)
        : settings;
  }
}
