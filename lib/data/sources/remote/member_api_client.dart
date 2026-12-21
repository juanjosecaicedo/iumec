import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';

/// Requests to the member API (`/api/v1/public/member/...`). The member token
/// is attached by [AppHttpClient]; Laravel's messages are kept as they come.
class MemberApiClient {
  final http.Client _client;
  const MemberApiClient(this._client);

  static const base = '${ApiConstants.baseUrl}/api/v1/public/member';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) =>
      _send(() => _client.get(Uri.parse('$base$path').replace(queryParameters: query), headers: _headers));

  Future<Map<String, dynamic>> post(String path, [Map<String, dynamic>? body]) =>
      _send(() => _client.post(Uri.parse('$base$path'), headers: _headers, body: jsonEncode(body ?? {})));

  Future<Map<String, dynamic>> patch(String path, Map<String, dynamic> body) =>
      _send(() => _client.patch(Uri.parse('$base$path'), headers: _headers, body: jsonEncode(body)));

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) =>
      _send(() => _client.put(Uri.parse('$base$path'), headers: _headers, body: jsonEncode(body)));

  /// GET outside `/member`, e.g. `public/avatar-presets`.
  Future<Map<String, dynamic>> getPublic(String path) =>
      _send(() => _client.get(Uri.parse(base).resolve(path), headers: _headers));

  /// Sends a multipart form with one file.
  Future<Map<String, dynamic>> upload(
    String path, {
    required String field,
    required List<int> bytes,
    required String filename,
    Map<String, String> fields = const {},
  }) {
    final request = http.MultipartRequest('POST', Uri.parse('$base$path'))
      ..headers.addAll({'Accept': 'application/json', 'X-Public-Api-Key': ApiConstants.publicApiKey})
      ..fields.addAll(fields)
      ..files.add(http.MultipartFile.fromBytes(field, bytes, filename: filename));
    return _send(() async => http.Response.fromStream(await _client.send(request).timeout(const Duration(minutes: 2))));
  }

  Future<Map<String, dynamic>> delete(String path) =>
      _send(() => _client.delete(Uri.parse('$base$path'), headers: _headers));

  /// The `data` object of a response, or the whole body when there is none.
  static Map<String, dynamic> data(Map<String, dynamic> body) =>
      body['data'] is Map<String, dynamic> ? body['data'] as Map<String, dynamic> : body;

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request();
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return _decode(response.body) ?? const {};
      }
      _throwForStatus(response);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Never _throwForStatus(http.Response response) {
    final body = _decode(response.body);
    final message = body?['message'] as String?;
    switch (response.statusCode) {
      case 401:
        throw ForbiddenFailure(message ?? 'Inicia sesión de nuevo para continuar.');
      case 403:
        throw ForbiddenFailure(message ?? 'No tienes acceso a este contenido.');
      case 404:
        throw NotFoundFailure(message ?? 'No encontrado.');
      case 409:
      case 422:
        throw ValidationFailure(message ?? 'Revisa los datos e inténtalo de nuevo.');
      case 429:
        throw const TooManyRequestsFailure();
    }
    throw ServerFailure(message ?? 'Error ${response.statusCode}.');
  }

  Map<String, dynamic>? _decode(String raw) {
    if (raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}
