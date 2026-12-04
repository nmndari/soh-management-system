import '../models/complaint.dart';
import 'api_client.dart';

/// Оршин суугчийн санал гомдлын API.
/// Илгээсэн хүсэлт админ вебийн "Санал гомдол" хуудсанд очиж, хариу нь энд харагдана.
class ComplaintService {
  ComplaintService(this._api);

  final ApiClient _api;

  Future<List<Complaint>> list() async {
    final response = await _api.get('/app/complaints?limit=50');
    final data = response['data'];
    return data is List
        ? data.whereType<Map<String, dynamic>>().map(Complaint.fromJson).toList()
        : <Complaint>[];
  }

  Future<Complaint> get(int id) async {
    final response = await _api.get('/app/complaints/$id');
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Хүсэлтийн мэдээллийг уншиж чадсангүй.');
    }
    return Complaint.fromJson(data);
  }

  Future<Complaint> create({
    required String type,
    required String title,
    required String content,
    int? categoryId,
  }) async {
    final response = await _api.post(
      '/app/complaints',
      body: {
        'type': type,
        'title': title.trim(),
        'content': content.trim(),
        if (categoryId != null) 'categoryId': categoryId,
      },
    );
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Хүсэлт илгээгдсэн эсэхийг шалгаж чадсангүй.');
    }
    return Complaint.fromJson(data);
  }

  /// Гомдлын ангиллууд (апп тохиргооноос)
  Future<List<ComplaintCategory>> categories() async {
    final response = await _api.get('/app/config');
    final data = response['data'];
    final categories = data is Map<String, dynamic> ? data['categories'] : null;
    final list = categories is Map<String, dynamic> ? categories['complaint'] : null;
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .where((item) => item['id'] is int && item['name'] is String)
        .map(
          (item) => ComplaintCategory(
            id: item['id'] as int,
            name: item['name'] as String,
          ),
        )
        .toList();
  }
}
