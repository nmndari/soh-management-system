import '../models/poll.dart';
import 'api_client.dart';

/// Оршин суугчийн санал асуулгын API.
class PollService {
  PollService(this._api);

  final ApiClient _api;

  Future<List<Poll>> list() async {
    final response = await _api.get('/app/polls?limit=50');
    final data = response['data'];
    return data is List
        ? data.whereType<Map<String, dynamic>>().map(Poll.fromJson).toList()
        : <Poll>[];
  }

  Future<Poll> get(int id) async {
    final response = await _api.get('/app/polls/$id');
    return _poll(response, 'Санал асуулгыг уншиж чадсангүй.');
  }

  /// Хариулт илгээнэ. Хоосон текст, сонголтгүй асуултыг явуулахгүй.
  Future<Poll> vote(int id, List<PollAnswer> answers) async {
    final payload = <Map<String, dynamic>>[];
    for (final answer in answers) {
      final text = answer.text?.trim();
      final optionIds = answer.optionIds;
      if (optionIds != null && optionIds.isNotEmpty) {
        payload.add({'questionId': answer.questionId, 'optionIds': optionIds});
      } else if (text != null && text.isNotEmpty) {
        payload.add({'questionId': answer.questionId, 'text': text});
      }
    }
    final response = await _api.post(
      '/app/polls/$id/vote',
      body: {'answers': payload},
    );
    return _poll(response, 'Хариулт илгээгдсэн эсэхийг шалгаж чадсангүй.');
  }

  Poll _poll(Map<String, dynamic> response, String error) {
    final data = response['data'];
    if (data is! Map<String, dynamic>) throw ApiException(error);
    return Poll.fromJson(data);
  }
}
