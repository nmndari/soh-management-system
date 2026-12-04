import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soh_app/models/app_notification.dart';
import 'package:soh_app/services/api_client.dart';
import 'package:soh_app/services/notification_api.dart';
import 'package:soh_app/services/session_store.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  test('шинэ мэдэгдлийг afterId, alertOnly-оор авч, уншаагүй тоог уншина', () async {
    final requests = <http.Request>[];
    final api = NotificationApi(
      ApiClient(
        SessionStore(),
        client: MockClient((request) async {
          requests.add(request);
          return _json({
            'data': [
              {
                'id': 42,
                'type': 'announcement_published',
                'title': 'Лифтний засвар',
                'message': 'Маргааш',
                'refType': 'announcement',
                'refId': 7,
                'createdAt': '2026-12-04T03:00:00Z',
                'read': false,
              },
            ],
            'meta': {'unreadCount': 3},
          });
        }),
      ),
    );

    final result = await api.list(limit: 20, afterId: 40, alertOnly: true);

    expect(requests.single.url.path, endsWith('/app/notifications'));
    expect(requests.single.url.queryParameters, {
      'limit': '20',
      'afterId': '40',
      'alertOnly': 'true',
    });
    expect(result.unreadCount, 3);
    expect(result.items.single.id, 42);
    expect(result.items.single.refId, 7);
    expect(result.items.single.read, isFalse);
  });

  test('уншсан болгоход PATCH, тохиргоо хадгалахад PUT илгээнэ', () async {
    final requests = <http.Request>[];
    final api = NotificationApi(
      ApiClient(
        SessionStore(),
        client: MockClient((request) async {
          requests.add(request);
          if (request.method == 'PATCH') return http.Response('', 204);
          return _json({'data': jsonDecode(request.body)});
        }),
      ),
    );

    await api.markRead(42);
    final saved = await api.saveSettings(
      const NotificationSettings(announcements: false),
    );

    expect(requests[0].method, 'PATCH');
    expect(requests[0].url.path, endsWith('/app/notifications/42/read'));
    expect(requests[1].method, 'PUT');
    expect(requests[1].url.path, endsWith('/app/notification-settings'));
    expect(jsonDecode(requests[1].body), {
      'pushEnabled': true,
      'announcements': false,
      'meetings': true,
      'polls': true,
      'complaints': true,
    });
    expect(saved.announcements, isFalse);
  });

  test('тохиргоо ирээгүй талбарыг асаалттай гэж үзнэ (анхдагч)', () {
    final settings = NotificationSettings.fromJson({'polls': false});
    expect(settings.pushEnabled, isTrue);
    expect(settings.polls, isFalse);
    expect(settings.complaints, isTrue);
  });
}
