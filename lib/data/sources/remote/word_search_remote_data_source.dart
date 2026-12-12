import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/word_search_map.dart';
import '../../../domain/entities/word_search_play.dart';
import '../../models/word_search_model.dart';
import '../../models/word_search_play_model.dart';
import '../../models/word_search_ranking_model.dart';
import '../../../domain/entities/word_search_ranking.dart';

/// Bible word search endpoints. The member token is attached by [AppHttpClient].
@lazySingleton
class WordSearchRemoteDataSource {
  final http.Client _client;
  const WordSearchRemoteDataSource(this._client);

  static const _base = '${ApiConstants.baseUrl}/api/v1/public/member/word-search';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<WordSearchMap> getMap() async =>
      WordSearchModel.map(await _send('GET', '$_base/map', 'cargar la sopa de letras'));

  Future<WordSearchLeaderboard> getLeaderboard(WordSearchRankPeriod period, WordSearchRankScope scope) async =>
      WordSearchRankingModel.fromJson(
        await _send('GET', '$_base/leaderboard?period=${period.name}&scope=${scope.name}', 'cargar las posiciones'),
      );

  /// Shows or hides the member in every ranking; returns the new state.
  Future<bool> setRankingVisibility({required bool hidden}) async =>
      (await _send('PUT', '$_base/ranking-visibility', 'guardar tu preferencia', {'hidden': hidden}))['hidden'] == true;

  Future<WordSearchWorldLevels> getWorld(int worldId) async =>
      WordSearchModel.worldLevels(await _send('GET', '$_base/worlds/$worldId', 'cargar el mundo'));

  Future<WordSearchAttemptStart> start(int levelId) async =>
      WordSearchPlayModel.start(await _send('POST', '$_base/levels/$levelId/attempts', 'abrir el nivel', const {}));

  Future<WordSearchHint> hint(String attemptId, String word) async =>
      WordSearchPlayModel.hint(await _send('POST', '$_base/attempts/$attemptId/hints', 'pedir una pista', {'word': word}));

  Future<WordSearchLevelResult> complete({
    required String attemptId,
    required List<WordSearchFound> found,
    String? hiddenAnswer,
    required int durationMs,
  }) async {
    final body = {
      'found': [
        for (final f in found) {'word': f.word, 'start': f.start.toJson(), 'end': f.end.toJson()},
      ],
      'hidden_answer': ?hiddenAnswer,
      'duration_ms': durationMs,
    };
    return WordSearchPlayModel.result(await _send('POST', '$_base/attempts/$attemptId/complete', 'terminar el nivel', body));
  }

  Future<Map<String, dynamic>> _send(String method, String url, String action, [Map<String, dynamic>? body]) async {
    try {
      final uri = Uri.parse(url);
      final response = switch (method) {
        'GET' => await _client.get(uri, headers: _headers),
        'PUT' => await _client.put(uri, headers: _headers, body: jsonEncode(body ?? const {})),
        _ => await _client.post(uri, headers: _headers, body: jsonEncode(body ?? const {})),
      };
      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        return decoded['data'] is Map<String, dynamic> ? decoded['data'] as Map<String, dynamic> : decoded;
      }
      _throwForStatus(response, action);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Never _throwForStatus(http.Response response, String action) {
    String? message;
    try {
      message = (jsonDecode(response.body) as Map<String, dynamic>)['message'] as String?;
    } catch (_) {}
    switch (response.statusCode) {
      case 401:
        throw ForbiddenFailure(message ?? 'Inicia sesión de nuevo para continuar.');
      case 403:
        throw ForbiddenFailure(message ?? 'Este nivel todavía no está disponible.');
      case 404:
        throw NotFoundFailure(message ?? 'Nivel no disponible.');
      case 409:
      case 422:
        throw ValidationFailure(message ?? 'No se pudo $action.');
      case 429:
        throw const TooManyRequestsFailure();
    }
    throw ServerFailure(message ?? 'Error ${response.statusCode} al $action.');
  }
}
