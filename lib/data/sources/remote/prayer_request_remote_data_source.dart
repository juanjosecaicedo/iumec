import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/create_prayer_request_params.dart';
import '../../models/prayer_request_model.dart';
import '../../models/prayer_request_page_model.dart';

@lazySingleton
class PrayerRequestRemoteDataSource {
  final http.Client _client;
  const PrayerRequestRemoteDataSource(this._client);

  static const _base =
      '${ApiConstants.baseUrl}/api/v1/public/member/prayer-requests';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<PrayerRequestPageModel> getPrayerRequests({
    required int memberId,
    bool mine = false,
    String? status,
    String? search,
    String? category,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final query = <String, String>{
        'member_id': memberId.toString(),
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (mine) 'mine': '1',
        if (status != null && status.isNotEmpty) 'status': status,
        if (search != null && search.trim().isNotEmpty)
          'search': search.trim(),
        if (category != null && category.isNotEmpty) 'category': category,
      };
      final uri = Uri.parse(_base).replace(queryParameters: query);
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return PrayerRequestPageModel.fromJson(body);
      }
      _throwForStatus(response, 'cargar las peticiones');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<PrayerRequestModel> createPrayerRequest(
    CreatePrayerRequestParams params,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse(_base),
        headers: _headers,
        body: jsonEncode({
          'member_id': params.memberId,
          'title': params.title,
          'description': params.description,
          'visibility': params.visibility,
          'category': params.category,
          'is_urgent': params.isUrgent,
        }),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? body;
        return PrayerRequestModel.fromJson(data);
      }
      _throwForStatus(response, 'crear la petición');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<PrayerRequestModel> togglePray({
    required int id,
    required int memberId,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/$id/pray'),
        headers: _headers,
        body: jsonEncode({'member_id': memberId}),
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? body;
        return PrayerRequestModel.fromJson(data);
      }
      _throwForStatus(response, 'registrar tu oración');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<PrayerRequestModel> markAnswered({
    required int id,
    required int memberId,
    String? answeredNote,
    bool shareAsTestimony = false,
    bool testimonyAnonymous = false,
  }) async {
    try {
      final response = await _client.patch(
        Uri.parse('$_base/$id/answer'),
        headers: _headers,
        body: jsonEncode({
          'member_id': memberId,
          if (answeredNote != null && answeredNote.trim().isNotEmpty)
            'answered_note': answeredNote.trim(),
          if (shareAsTestimony) 'share_as_testimony': true,
          if (shareAsTestimony) 'testimony_anonymous': testimonyAnonymous,
        }),
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? body;
        return PrayerRequestModel.fromJson(data);
      }
      _throwForStatus(response, 'marcar como respondida');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Never _throwForStatus(http.Response response, String action) {
    final decoded = _tryDecode(response.body);
    final message = decoded?['message'] as String?;

    if (response.statusCode == 422) {
      final rawErrors = decoded?['errors'] as Map<String, dynamic>? ?? {};
      final fieldErrors = rawErrors.map(
        (key, value) => MapEntry(
          key,
          (value as List<dynamic>).map((e) => e.toString()).toList(),
        ),
      );
      throw ValidationFailure(
        message ?? 'Datos inválidos al $action.',
        fieldErrors: fieldErrors,
      );
    }
    if (response.statusCode == 403) {
      throw ForbiddenFailure(
        message ?? 'No tienes permiso para realizar esta acción.',
      );
    }
    if (response.statusCode == 404) {
      throw NotFoundFailure(message ?? 'Petición de oración no encontrada.');
    }
    if (response.statusCode == 429) {
      throw const TooManyRequestsFailure();
    }
    throw ServerFailure(
      message ?? 'Error ${response.statusCode} al $action.',
    );
  }

  Map<String, dynamic>? _tryDecode(String raw) {
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
