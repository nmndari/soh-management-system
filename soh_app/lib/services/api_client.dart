import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'session_store.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient(this._session, {http.Client? client})
    : _client = client ?? http.Client();

  final SessionStore _session;
  final http.Client _client;
  Future<bool>? _refreshInFlight;

  static const _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');

  Uri get _baseUri {
    if (_configuredBaseUrl.isNotEmpty) {
      return Uri.parse(
        _configuredBaseUrl.endsWith('/')
            ? _configuredBaseUrl.substring(0, _configuredBaseUrl.length - 1)
            : _configuredBaseUrl,
      );
    }
    final host = Platform.isAndroid ? '10.0.2.2' : '127.0.0.1';
    return Uri.parse('http://$host:4000/api/v1');
  }

  Uri _uri(String path) => Uri.parse('${_baseUri.toString()}$path');

  Future<Map<String, dynamic>> get(String path) async {
    final response = await _request('GET', path);
    return _asMap(response);
  }

  Future<Map<String, dynamic>> post(String path, {Object? body}) async {
    final response = await _request(
      'POST',
      path,
      body: body ?? const <String, Object?>{},
    );
    return response == null ? <String, dynamic>{} : _asMap(response);
  }

  Future<Map<String, dynamic>> put(String path, {Object? body}) async {
    final response = await _request(
      'PUT',
      path,
      body: body ?? const <String, Object?>{},
    );
    return _asMap(response);
  }

  Future<Map<String, dynamic>> patch(String path, {Object? body}) async {
    final response = await _request('PATCH', path, body: body);
    return response == null ? <String, dynamic>{} : _asMap(response);
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Object? body,
    bool retry = true,
  }) async {
    http.Response response;
    try {
      response = await _send(method, path, body: body);
    } on ApiException {
      rethrow;
    } on Object {
      throw const ApiException(
        'Сервертэй холбогдож чадсангүй. Сервер ажиллаж байгаа эсэхийг шалгана уу.',
        code: 'NETWORK',
      );
    }

    if (response.statusCode == 401 && retry && !path.startsWith('/auth/')) {
      final refreshed = await _refreshTokens();
      if (refreshed) return _request(method, path, body: body, retry: false);
      await _session.clear();
      throw const ApiException(
        'Нэвтрэлтийн хугацаа дууссан. Дахин нэвтэрнэ үү.',
        statusCode: 401,
      );
    }

    if (response.statusCode == 204) return null;
    final decoded = _decode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _apiError(response.statusCode, decoded);
    }
    return decoded;
  }

  Future<http.Response> _send(String method, String path, {Object? body}) {
    final headers = <String, String>{'Accept': 'application/json'};
    final token = _session.accessToken;
    if (token != null && token.isNotEmpty) {
      headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
    }
    if (body != null)
      headers[HttpHeaders.contentTypeHeader] = 'application/json';

    final request = http.Request(method, _uri(path))..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);
    return _client
        .send(request)
        .timeout(const Duration(seconds: 20))
        .then((streamed) => http.Response.fromStream(streamed));
  }

  Future<bool> _refreshTokens() async {
    final running = _refreshInFlight;
    if (running != null) return running;
    final refreshToken = _session.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return false;

    final future = _performRefresh(refreshToken);
    _refreshInFlight = future;
    try {
      return await future;
    } finally {
      _refreshInFlight = null;
    }
  }

  Future<bool> _performRefresh(String refreshToken) async {
    try {
      final response = await _client
          .post(
            _uri('/auth/refresh'),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'refreshToken': refreshToken}),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode < 200 || response.statusCode >= 300) return false;
      final decoded = _decode(response.body);
      final data = _asMap(_asMap(decoded)['data']);
      final access = data['accessToken'] as String?;
      final refresh = data['refreshToken'] as String?;
      if (access == null || refresh == null) return false;
      await _session.updateTokens(accessToken: access, refreshToken: refresh);
      return true;
    } on Object {
      return false;
    }
  }

  dynamic _decode(String body) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }

  ApiException _apiError(int status, dynamic decoded) {
    final error = decoded is Map<String, dynamic> ? decoded['error'] : null;
    if (error is Map<String, dynamic>) {
      final message =
          error['message'] as String? ?? 'Алдаа гарлаа. Дахин оролдоно уу.';
      final fields = error['fields'];
      if (fields is Map) {
        final details = fields.values.expand(
          (value) => value is List ? value : [value],
        );
        final text = details
            .whereType<String>()
            .where((item) => item.isNotEmpty)
            .join('\n');
        if (text.isNotEmpty)
          return ApiException('$message\n$text', statusCode: status);
      }
      return ApiException(
        message,
        statusCode: status,
        code: error['code'] as String?,
      );
    }
    return ApiException('Алдаа гарлаа. Дахин оролдоно уу.', statusCode: status);
  }

  Map<String, dynamic> _asMap(dynamic value) =>
      value is Map<String, dynamic> ? value : <String, dynamic>{};
}
