import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/di/injection.dart';
import '../../../core/errors/failures.dart';
import '../../../presentation/providers/app_config_provider.dart';
import '../../../presentation/providers/app_settings_provider.dart';

/// One door to the member API of the worship module and of the chat.
///
/// Paths are relative to `/api/v1/public/member/`, e.g. `worship/plans` or
/// `chat/conversations`. The member's token is added by the HTTP client. Every
/// failure leaves here as a [Failure], so data sources never parse status codes.
@lazySingleton
class WorshipApi {
  final http.Client _client;
  const WorshipApi(this._client);

  static const _root = '${ApiConstants.baseUrl}/api/v1/public/member';
  // Content-Type is set per request: JSON, or multipart with its boundary.
  static const _headers = {
    'Accept': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  String _acceptLanguage() {
    final apiLang = sl.isRegistered<AppConfigProvider>()
        ? sl<AppConfigProvider>().config?.systemLanguage
        : null;
    if (sl.isRegistered<AppSettingsProvider>()) {
      return sl<AppSettingsProvider>().resolveLanguageCode(apiLang);
    }
    return apiLang?.toLowerCase().startsWith('en') == true ? 'en' : 'es';
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Map<String, dynamic>> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<Map<String, dynamic>> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path, {Object? body}) =>
      _send('DELETE', path, body: body);

  /// POSTs a multipart form: [fields] as text parts and [files] as
  /// `(field, filename, bytes)`. Used for song files and song imports.
  Future<Map<String, dynamic>> upload(
    String path, {
    Map<String, String> fields = const {},
    List<(String, String, List<int>)> files = const [],
  }) {
    final request = http.MultipartRequest('POST', Uri.parse('$_root/$path'))
      ..fields.addAll(fields)
      ..files.addAll([
        for (final (field, name, bytes) in files)
          http.MultipartFile.fromBytes(field, bytes, filename: name),
      ]);
    return _dispatch(request);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) {
    final request =
        http.Request(
            method,
            Uri.parse('$_root/$path').replace(queryParameters: query),
          )
          ..headers['Content-Type'] = 'application/json';
    if (body != null) request.body = jsonEncode(body);
    return _dispatch(request);
  }

  Future<Map<String, dynamic>> _dispatch(http.BaseRequest request) async {
    final http.Response response;
    request.headers
      ..addAll(_headers)
      ..['Accept-Language'] = _acceptLanguage();
    try {
      response = await http.Response.fromStream(await _client.send(request));
    } on http.ClientException {
      throw const NetworkFailure();
    } on SocketException {
      throw const NetworkFailure();
    } on TimeoutException {
      throw const NetworkFailure();
    } on IOException {
      throw const NetworkFailure();
    }
    final decoded = _decode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) return decoded;
    throw _failureFor(response.statusCode, decoded);
  }

  Map<String, dynamic> _decode(String raw) {
    try {
      final value = jsonDecode(raw);
      return value is Map<String, dynamic> ? value : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Failure _failureFor(int status, Map<String, dynamic> body) {
    final message = body['message'] as String?;
    switch (status) {
      case 401:
        return ServerFailure(message ?? 'Tu sesión venció. Ingresa de nuevo.');
      case 403:
        return ForbiddenFailure(message ?? 'No tienes permiso para esto.');
      case 404:
        return NotFoundFailure(message ?? 'No se encontró lo que buscas.');
      case 409:
        final conflicts = body['conflicts'];
        return ConflictFailure(
          message ?? 'Hay un conflicto con otra programación.',
          body: body,
          details: conflicts is List
              ? conflicts.whereType<Map<String, dynamic>>().toList()
              : const [],
        );
      case 422:
        return ValidationFailure(
          message ?? 'Revisa los datos e intenta de nuevo.',
          fieldErrors: _fieldErrors(body['errors']),
        );
      case 429:
        return const TooManyRequestsFailure();
    }
    return ServerFailure(message ?? 'Error de servidor. Intenta de nuevo.');
  }

  Map<String, List<String>> _fieldErrors(Object? raw) {
    if (raw is! Map<String, dynamic>) return const {};
    return {
      for (final e in raw.entries)
        e.key: [if (e.value is List) ...(e.value as List).map((x) => '$x')],
    };
  }
}
