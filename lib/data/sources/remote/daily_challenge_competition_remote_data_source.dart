import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/daily_challenge_competition.dart';
import '../../models/daily_challenge_competition_model.dart';

/// Competitions between cells or churches: applications, votes and rounds.
@lazySingleton
class DailyChallengeCompetitionRemoteDataSource {
  final http.Client _client;
  const DailyChallengeCompetitionRemoteDataSource(this._client);

  static const _base = '${ApiConstants.baseUrl}/api/v1/public/member/daily-challenges/competitions';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<List<ChallengeCompetition>> list() async {
    final body = await _send('GET', '', 'cargar las competencias');
    final items = body['data'] is List ? (body['data'] as List).whereType<Map<String, dynamic>>() : const <Map<String, dynamic>>[];
    return items.map(ChallengeCompetitionModel.summary).toList();
  }

  Future<ChallengeCompetitionDetail> detail(int id) async =>
      ChallengeCompetitionModel.detail(_data(await _send('GET', '/$id', 'cargar la competencia')));

  Future<ChallengeCompetitionDetail> apply(int id, {String? pitch, int? unitId}) async => ChallengeCompetitionModel.detail(_data(
        await _send('POST', '/$id/candidacy', 'enviar tu postulación', {
          if (pitch != null && pitch.trim().isNotEmpty) 'pitch': pitch.trim(),
          if (unitId != null) 'unit_id': unitId,
        }),
      ));

  Future<ChallengeCompetitionDetail> withdraw(int id) async =>
      ChallengeCompetitionModel.detail(_data(await _send('DELETE', '/$id/candidacy', 'retirar tu postulación')));

  Future<ChallengeCompetitionDetail> vote(int id, int candidateId, {required bool add}) async =>
      ChallengeCompetitionModel.detail(_data(await _send(add ? 'POST' : 'DELETE', '/$id/candidates/$candidateId/vote', 'guardar tu voto')));

  Future<CompetitionRound> round(int id) async =>
      ChallengeCompetitionModel.round(_data(await _send('GET', '/$id/round', 'cargar la ronda')));

  Future<CompetitionRound> answer(int id, int questionId, {int? optionIndex, List<String>? words}) async =>
      ChallengeCompetitionModel.round(_data(await _send(
        'POST',
        '/$id/round/$questionId/answer',
        'enviar tu respuesta',
        optionIndex != null ? {'option_index': optionIndex} : {'words': words ?? const <String>[]},
      )));

  Future<Map<String, dynamic>> _send(String method, String path, String action, [Map<String, dynamic>? body]) async {
    try {
      final request = http.Request(method, Uri.parse('$_base$path'))..headers.addAll(_headers);
      if (body != null) request.body = jsonEncode(body);
      final response = await http.Response.fromStream(await _client.send(request));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      _throwForStatus(response, action);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Map<String, dynamic> _data(Map<String, dynamic> body) =>
      body['data'] is Map<String, dynamic> ? body['data'] as Map<String, dynamic> : body;

  Never _throwForStatus(http.Response response, String action) {
    Map<String, dynamic>? decoded;
    try {
      decoded = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {}
    final message = decoded?['message'] as String?;
    switch (response.statusCode) {
      case 401:
      case 403:
        throw ForbiddenFailure(message ?? 'Inicia sesión de nuevo para continuar.');
      case 404:
        throw NotFoundFailure(message ?? 'La competencia no está disponible.');
      case 409:
      case 422:
        throw ValidationFailure(message ?? 'No se pudo $action.');
      case 429:
        throw const TooManyRequestsFailure();
    }
    throw ServerFailure(message ?? 'Error ${response.statusCode} al $action.');
  }
}
