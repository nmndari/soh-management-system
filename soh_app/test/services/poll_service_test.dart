import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soh_app/models/poll.dart';
import 'package:soh_app/services/api_client.dart';
import 'package:soh_app/services/poll_service.dart';
import 'package:soh_app/services/session_store.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, dynamic> _poll({
  bool responded = false,
  String status = 'active',
}) => {
  'id': 7,
  'title': 'Лифт солих уу?',
  'status': status,
  'oneResponse': true,
  'myResponded': responded,
  'questions': [
    {
      'id': 1,
      'title': 'Санал',
      'type': 'single',
      'required': true,
      'options': [
        {'id': 10, 'text': 'Тийм'},
        {'id': 11, 'text': 'Үгүй'},
      ],
    },
    {
      'id': 2,
      'title': 'Тайлбар',
      'type': 'long',
      'required': false,
      'options': [],
    },
  ],
};

void main() {
  test('хариултыг POST /app/polls/:id/vote руу хоосныг хасч илгээнэ', () async {
    final requests = <http.Request>[];
    final service = PollService(
      ApiClient(
        SessionStore(),
        client: MockClient((request) async {
          requests.add(request);
          return _json({'data': _poll(responded: true)});
        }),
      ),
    );

    final updated = await service.vote(7, const [
      PollAnswer(questionId: 1, optionIds: [10]),
      PollAnswer(questionId: 2, text: '   '),
    ]);

    expect(requests.single.method, 'POST');
    expect(requests.single.url.path, endsWith('/app/polls/7/vote'));
    expect(jsonDecode(requests.single.body), {
      'answers': [
        {
          'questionId': 1,
          'optionIds': [10],
        },
      ],
    });
    expect(updated.myResponded, isTrue);
    expect(updated.canRespond, isFalse);
    expect(updated.statusLabel, 'Хариулсан');
  });

  test('идэвхтэй, хариулаагүй санал асуулгад хариулж болно', () async {
    final service = PollService(
      ApiClient(
        SessionStore(),
        client: MockClient((_) async => _json({'data': _poll()})),
      ),
    );

    final poll = await service.get(7);

    expect(poll.canRespond, isTrue);
    expect(poll.questions.first.isChoice, isTrue);
    expect(poll.questions.last.isChoice, isFalse);
    expect(poll.questions.first.options.map((o) => o.text), ['Тийм', 'Үгүй']);
  });

  test('хаагдсан санал асуулгад хариулахгүй', () {
    final poll = Poll.fromJson(_poll(status: 'closed'));
    expect(poll.canRespond, isFalse);
    expect(poll.statusLabel, 'Хаагдсан');
  });
}
