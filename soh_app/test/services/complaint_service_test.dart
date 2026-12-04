import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soh_app/services/api_client.dart';
import 'package:soh_app/services/complaint_service.dart';
import 'package:soh_app/services/session_store.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  test('хүсэлт илгээхэд POST /app/complaints руу цэвэрлэсэн утга явуулна', () async {
    final requests = <http.Request>[];
    final service = ComplaintService(
      ApiClient(
        SessionStore(),
        client: MockClient((request) async {
          requests.add(request);
          return _json({
            'data': {
              'id': 9,
              'type': 'maintenance',
              'title': 'Гэрэл асахгүй',
              'content': '3-р давхар',
              'status': 'new',
              'category': 'Засвар',
              'createdAt': '2026-12-04T03:00:00Z',
              'replyCount': 0,
              'replies': [],
            },
          }, 201);
        }),
      ),
    );

    final created = await service.create(
      type: 'maintenance',
      title: '  Гэрэл асахгүй  ',
      content: ' 3-р давхар ',
      categoryId: 15,
    );

    expect(requests.single.method, 'POST');
    expect(requests.single.url.path, endsWith('/app/complaints'));
    expect(jsonDecode(requests.single.body), {
      'type': 'maintenance',
      'title': 'Гэрэл асахгүй',
      'content': '3-р давхар',
      'categoryId': 15,
    });
    expect(created.id, 9);
    expect(created.typeLabel, 'Засварын хүсэлт');
    expect(created.statusLabel, 'Шинэ');
  });

  test('дэлгэрэнгүйд СӨХ-ийн хариуг (админ) ялгаж уншина', () async {
    final service = ComplaintService(
      ApiClient(
        SessionStore(),
        client: MockClient(
          (_) async => _json({
            'data': {
              'id': 3,
              'type': 'complaint',
              'title': 'Хогийн сав',
              'content': 'Дүүрсэн',
              'status': 'in_progress',
              'replies': [
                {
                  'id': 1,
                  'authorType': 'admin',
                  'authorName': 'Администратор',
                  'message': 'Маргааш ачна',
                  'createdAt': '2026-12-04T04:00:00Z',
                },
              ],
            },
          }),
        ),
      ),
    );

    final complaint = await service.get(3);

    expect(complaint.statusLabel, 'Шийдвэрлэж байна');
    expect(complaint.replies.single.fromAdmin, isTrue);
    expect(complaint.replies.single.message, 'Маргааш ачна');
  });

  test('ангиллыг апп тохиргооноос уншина', () async {
    final service = ComplaintService(
      ApiClient(
        SessionStore(),
        client: MockClient(
          (_) async => _json({
            'data': {
              'categories': {
                'complaint': [
                  {'id': 15, 'name': 'Засвар'},
                  {'id': 16, 'name': 'Цэвэрлэгээ'},
                ],
              },
            },
          }),
        ),
      ),
    );

    final categories = await service.categories();

    expect(categories.map((c) => c.name), ['Засвар', 'Цэвэрлэгээ']);
  });
}
