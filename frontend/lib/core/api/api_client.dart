import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

typedef Json = Map<String, dynamic>;

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Gửi request tới Spring Web API, dùng chung cho mọi repository.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  // Trên điện thoại, localhost là chính điện thoại nên phải truyền IP máy chạy backend khi build:
  // flutter build apk --dart-define=API_URL=http://192.168.1.10:8080/api
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:8080/api',
  );

  static const _timeout = Duration(seconds: 10);
  static const _unreachable = ApiException(
    'Không kết nối được tới server. Hãy kiểm tra backend đã chạy chưa.',
  );

  final http.Client _client;

  Future<T> getOne<T>(String path, T Function(Json) fromJson) async =>
      fromJson(await _send('GET', path) as Json);

  Future<List<T>> getList<T>(
    String path,
    T Function(Json) fromJson, {
    Map<String, String> query = const {},
  }) async {
    final items = await _send('GET', path, query: query) as List;
    return items.cast<Json>().map(fromJson).toList();
  }

  /// Chưa có [id] thì thêm mới (POST), có rồi thì sửa (PUT).
  Future<void> save(String path, int? id, Json body) => switch (id) {
    null => _send('POST', path, body: body),
    final id => _send('PUT', '$path/$id', body: body),
  };

  Future<void> delete(String path, int id) => _send('DELETE', '$path/$id');

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String> query = const {},
    Json? body,
  }) async {
    var uri = Uri.parse('$baseUrl$path');
    if (query.isNotEmpty) uri = uri.replace(queryParameters: query);
    final request = http.Request(method, uri);
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _client.send(request).then(http.Response.fromStream).timeout(_timeout);
    } on http.ClientException {
      throw _unreachable;
    } on TimeoutException {
      throw _unreachable;
    }

    final data = _decode(response);
    if (response.statusCode < 400) return data;
    throw ApiException(switch (data) {
      {'message': final String message} => message,
      _ => 'Lỗi server (${response.statusCode})',
    });
  }

  Object? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiException('Server trả về dữ liệu không hợp lệ (${response.statusCode})');
    }
  }
}
