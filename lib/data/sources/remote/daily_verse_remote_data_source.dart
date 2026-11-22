import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/daily_verse.dart';
import '../../models/daily_verse_model.dart';
import '../../models/daily_verse_my_assignment_model.dart';

@lazySingleton
class DailyVerseRemoteDataSource {
  final http.Client _client;

  const DailyVerseRemoteDataSource(this._client);

  static const _base = '${ApiConstants.baseUrl}/api/v1/public/daily-verses';

  static const _headers = {
    'Accept': 'application/vnd.api+json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<DailyVerseTodayModel> getToday({
    int? churchId,
    int? memberId,
    String? documentNumber,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (churchId != null) {
        queryParams['church_id'] = churchId.toString();
      }
      if (memberId != null) {
        queryParams['member_id'] = memberId.toString();
      }
      if (documentNumber != null && documentNumber.trim().isNotEmpty) {
        queryParams['document_number'] = documentNumber.trim();
      }

      final uri = Uri.parse('$_base/today').replace(
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );

      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return DailyVerseTodayModel.fromJson(body);
      }

      if (response.statusCode == 404) {
        final body = _safeJsonDecode(response.body);
        throw NotFoundFailure(
          body['message'] as String? ?? 'No se encontró el versículo diario.',
        );
      }

      if (response.statusCode == 422) {
        final body = _safeJsonDecode(response.body);
        throw ValidationFailure(
          body['message'] as String? ?? 'Parámetros inválidos.',
        );
      }

      if (response.statusCode == 429) {
        throw const TooManyRequestsFailure();
      }

      throw ServerFailure(
        'Error ${response.statusCode} al cargar el versículo diario.',
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<DailyVerseMyAssignmentResponseModel> getMyAssignment({
    int? churchId,
    int? memberId,
    String? documentNumber,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (churchId != null) queryParams['church_id'] = churchId.toString();
      if (memberId != null) queryParams['member_id'] = memberId.toString();
      if (documentNumber != null && documentNumber.trim().isNotEmpty) {
        queryParams['document_number'] = documentNumber.trim();
      }

      final uri = Uri.parse('$_base/my-assignment').replace(
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );

      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return DailyVerseMyAssignmentResponseModel.fromJson(body);
      }

      final body = _safeJsonDecode(response.body);
      throw ServerFailure(
        body['message'] as String? ?? 'Error al consultar asignación.',
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<void> respondAssignment({
    required String token,
    required String decision,
    String? reason,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}/api/v1/daily-verse/respond/$token');
      final payload = <String, dynamic>{
        'decision': decision,
      };
      if (reason != null && reason.trim().isNotEmpty) {
        payload['reason'] = reason.trim();
      }

      final response = await _client
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return;
      }

      final body = _safeJsonDecode(response.body);
      throw ServerFailure(
        body['message'] as String? ?? 'Error al responder invitación.',
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<Map<String, dynamic>> uploadVideoFile({
    required String token,
    required String filePath,
  }) async {
    try {
      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/api/v1/daily-verse/content/$token/upload-video',
      );
      final request = http.MultipartRequest('POST', uri);
      request.headers['Accept'] = 'application/json';
      request.files.add(await http.MultipartFile.fromPath('video', filePath));

      final streamedResponse = await request.send().timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return (body['data'] as Map<String, dynamic>?) ?? const {};
      }

      final body = _safeJsonDecode(response.body);
      throw ServerFailure(
        body['message'] as String? ?? 'Error al subir video.',
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<DailyVerseModel> submitVerse({
    required String token,
    required Map<String, dynamic> data,
  }) async {
    try {
      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/api/v1/daily-verse/content/$token',
      );
      final response = await _client
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return DailyVerseModel.fromJson(body['data'] as Map<String, dynamic>);
      }

      final body = _safeJsonDecode(response.body);
      final msg = body['message'] as String? ?? 'Error al enviar versículo.';
      throw ValidationFailure(msg);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<void> recordView(RecordDailyVerseViewParams params) async {
    try {
      final uri = Uri.parse('$_base/${params.verseId}/views');
      final payload = <String, dynamic>{
        'story_index': params.storyIndex,
        'source_type': params.sourceType,
        'video_progress_percent': params.videoProgressPercent.clamp(0, 100),
      };

      if (params.memberId != null) {
        payload['member_id'] = params.memberId;
      }
      if (params.documentNumber != null &&
          params.documentNumber!.trim().isNotEmpty) {
        payload['document_number'] = params.documentNumber!.trim();
      }
      if (params.churchId != null) {
        payload['church_id'] = params.churchId;
      }
      if (params.viewerIdentifier != null &&
          params.viewerIdentifier!.trim().isNotEmpty) {
        payload['viewer_identifier'] = params.viewerIdentifier!.trim();
      }
      if (params.idempotencyKey != null &&
          params.idempotencyKey!.trim().isNotEmpty) {
        payload['idempotency_key'] = params.idempotencyKey!.trim();
      }

      final response = await _client
          .post(
            uri,
            headers: {
              ..._headers,
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 202) {
        return;
      }

      if (response.statusCode == 422) {
        final body = _safeJsonDecode(response.body);
        throw ValidationFailure(
          body['message'] as String? ?? 'Error al registrar visualización.',
        );
      }

      throw ServerFailure(
        'Error ${response.statusCode} al registrar visualización.',
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Map<String, dynamic> _safeJsonDecode(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } catch (_) {
      return const {};
    }
  }
}

