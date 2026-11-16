import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/pastoral_visit.dart';
import '../../models/pastoral_visit_model.dart';

@lazySingleton
class PastoralVisitRemoteDataSource {
  final http.Client _client;
  const PastoralVisitRemoteDataSource(this._client);

  static const _base =
      '${ApiConstants.baseUrl}/api/v1/public/member/pastoral-visits';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<List<PastoralVisitModel>> getVisits({required int memberId}) async {
    try {
      final uri = Uri.parse(
        _base,
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as List<dynamic>? ?? const [];
        return data
            .whereType<Map<String, dynamic>>()
            .map(PastoralVisitModel.fromJson)
            .toList();
      }
      throw ServerFailure('Error ${response.statusCode} al cargar tus visitas.');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<PastoralVisitModel> createVisit(
    CreatePastoralVisitParams params,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse(_base),
        headers: _headers,
        body: jsonEncode({
          'member_id': params.memberId,
          'visit_type': params.visitType,
          'reason': params.reason,
          'scheduled_at': ?params.scheduledAt,
          if (params.notes != null && params.notes!.trim().isNotEmpty)
            'notes': params.notes!.trim(),
        }),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return PastoralVisitModel.fromJson(
          body['data'] as Map<String, dynamic>? ?? body,
        );
      }
      throw ServerFailure(
        'Error ${response.statusCode} al solicitar la visita.',
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}
