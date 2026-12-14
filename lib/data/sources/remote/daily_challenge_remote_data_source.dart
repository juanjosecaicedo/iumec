import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/daily_challenge_groups.dart';
import '../../../domain/entities/daily_challenge_league.dart';
import '../../../domain/entities/daily_challenge_progress.dart';
import '../../models/daily_challenge_groups_model.dart';
import '../../models/daily_challenge_league_model.dart';
import '../../models/daily_challenge_model.dart';
import '../../models/daily_challenge_progress_model.dart';

/// Daily challenge endpoints. The member token is attached by [AppHttpClient].
@lazySingleton
class DailyChallengeRemoteDataSource {
  final http.Client _client;
  const DailyChallengeRemoteDataSource(this._client);

  static const _base =
      '${ApiConstants.baseUrl}/api/v1/public/member/daily-challenges';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<DailyChallengeTodayModel> getToday() async {
    final body = await _get(Uri.parse('$_base/today'), 'cargar el reto de hoy');
    return DailyChallengeTodayModel.fromJson(_data(body));
  }

  Future<DailyChallengeQuestionModel> getQuestion(int questionId) async {
    final body =
        await _get(Uri.parse('$_base/$questionId'), 'cargar la pregunta');
    return DailyChallengeQuestionModel.fromJson(_data(body));
  }

  Future<DailyChallengeStatsModel> getMyStats() async {
    final body = await _get(Uri.parse('$_base/me'), 'cargar tus puntos');
    return DailyChallengeStatsModel.fromJson(_data(body));
  }

  Future<DailyChallengeRankingModel> getRanking({String period = 'month'}) async {
    final uri = Uri.parse('$_base/leaderboard')
        .replace(queryParameters: {'period': period});
    return DailyChallengeRankingModel.fromJson(
      await _get(uri, 'cargar el ranking'),
    );
  }

  /// Shows or hides the member in the ranking; returns whether they are hidden.
  Future<bool> setRankingVisibility({required bool hidden}) async {
    try {
      final response = await _client.put(
        Uri.parse('$_base/ranking-visibility'),
        headers: _headers,
        body: jsonEncode({'hidden': hidden}),
      );
      if (response.statusCode == 200) {
        return _data(jsonDecode(response.body) as Map<String, dynamic>)['hidden'] == true;
      }
      _throwForStatus(response, 'guardar tu preferencia');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<DailyChallengeHistoryPageModel> getHistory({int page = 1}) async {
    final uri = Uri.parse('$_base/history')
        .replace(queryParameters: {'page': '$page', 'per_page': '10'});
    return DailyChallengeHistoryPageModel.fromJson(
      await _get(uri, 'cargar los retos anteriores'),
    );
  }

  Future<ChallengeProgress> getProgress() async {
    final body = await _get(Uri.parse('$_base/progress'), 'cargar tu progreso');
    return ChallengeGroupsModel.progress(_data(body));
  }

  /// [month] as 'YYYY-MM'; the current month when null.
  Future<ChallengeStreakInfo> getStreak({String? month}) async {
    final uri = Uri.parse('$_base/streak')
        .replace(queryParameters: month == null ? null : {'month': month});
    return ChallengeStreakModel.fromJson(_data(await _get(uri, 'cargar tu racha')));
  }

  Future<ChallengeMissions> getMissions() async {
    final body = await _get(Uri.parse('$_base/missions'), 'cargar tus misiones');
    return ChallengeMissionsModel.fromJson(_data(body));
  }

  Future<ChallengeLeague> getLeague() async {
    final body = await _get(Uri.parse('$_base/league'), 'cargar tu liga');
    return ChallengeLeagueModel.fromJson(_data(body));
  }

  Future<List<ChallengeBadge>> getBadges() async {
    final body = await _get(Uri.parse('$_base/badges'), 'cargar tus insignias');
    return _items(body).map(ChallengeBadgeModel.fromJson).toList();
  }

  Future<List<ChallengeGroupCompetition>> getGroups() async {
    final body = await _get(Uri.parse('$_base/groups'), 'cargar el reto de células');
    return _items(body).map(ChallengeGroupsModel.competition).toList();
  }

  List<Map<String, dynamic>> _items(Map<String, dynamic> body) =>
      body['data'] is List ? (body['data'] as List).whereType<Map<String, dynamic>>().toList() : const [];

  /// [optionId] answers a multiple-choice question; [words] (one per blank,
  /// in reading order) answers a passage.
  Future<DailyChallengeAnswerResultModel> submitAnswer({
    required int questionId,
    int? optionId,
    List<String>? words,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/$questionId/answer'),
        headers: _headers,
        body: jsonEncode(optionId != null ? {'option_id': optionId} : {'words': words ?? const <String>[]}),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return DailyChallengeAnswerResultModel.fromJson(
          _data(jsonDecode(response.body) as Map<String, dynamic>),
        );
      }
      _throwForStatus(response, 'enviar tu respuesta');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<Map<String, dynamic>> _get(Uri uri, String action) async {
    try {
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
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
      body['data'] is Map<String, dynamic>
          ? body['data'] as Map<String, dynamic>
          : body;

  Never _throwForStatus(http.Response response, String action) {
    final message = _tryDecode(response.body)?['message'] as String?;
    switch (response.statusCode) {
      case 401:
        throw ForbiddenFailure(message ?? 'Inicia sesión de nuevo para continuar.');
      case 403:
        throw ForbiddenFailure(message ?? 'El reto diario no está disponible.');
      case 404:
        throw NotFoundFailure(message ?? 'Pregunta no disponible.');
      case 409:
      case 422:
        throw ValidationFailure(message ?? 'No se pudo $action.');
      case 429:
        throw const TooManyRequestsFailure();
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
