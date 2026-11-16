import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/reading_plan_model.dart';

@lazySingleton
class ReadingPlanRemoteDataSource {
  final http.Client _client;
  const ReadingPlanRemoteDataSource(this._client);

  static const _base =
      '${ApiConstants.baseUrl}/api/v1/public/member/reading-plans';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<ReadingPlanPageModel> getReadingPlans({
    required int memberId,
    bool mine = false,
    String? category,
    String? search,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final query = <String, String>{
        'member_id': memberId.toString(),
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (mine) 'mine': '1',
        if (category != null && category.isNotEmpty) 'category': category,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      };
      final uri = Uri.parse(_base).replace(queryParameters: query);
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        return ReadingPlanPageModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      _throwForStatus(response, 'cargar los planes de lectura');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<ReadingPlanModel> getReadingPlanDetail({
    required int readingPlanId,
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/$readingPlanId',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return ReadingPlanModel.fromJson(
          body['data'] as Map<String, dynamic>? ?? body,
        );
      }
      _throwForStatus(response, 'cargar el plan de lectura');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<ReadingPlanModel> startReadingPlan({
    required int readingPlanId,
    required int memberId,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/$readingPlanId/start'),
        headers: _headers,
        body: jsonEncode({'member_id': memberId}),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return ReadingPlanModel.fromJson(
          body['data'] as Map<String, dynamic>? ?? body,
        );
      }
      _throwForStatus(response, 'iniciar el plan');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<ReadingPlanModel> completeDay({
    required int readingPlanId,
    required int dayId,
    required int memberId,
    String? personalNote,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/$readingPlanId/days/$dayId/complete'),
        headers: _headers,
        body: jsonEncode({
          'member_id': memberId,
          if (personalNote != null && personalNote.trim().isNotEmpty)
            'personal_note': personalNote.trim(),
        }),
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return ReadingPlanModel.fromJson(
          body['data'] as Map<String, dynamic>? ?? body,
        );
      }
      _throwForStatus(response, 'completar el día');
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
      throw ValidationFailure(message ?? 'Datos inválidos al $action.');
    }
    if (response.statusCode == 403) {
      throw ForbiddenFailure(
        message ?? 'No tienes permiso para realizar esta acción.',
      );
    }
    if (response.statusCode == 404) {
      throw NotFoundFailure(message ?? 'Plan de lectura no encontrado.');
    }
    throw ServerFailure(message ?? 'Error ${response.statusCode} al $action.');
  }

  Map<String, dynamic>? _tryDecode(String raw) {
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
