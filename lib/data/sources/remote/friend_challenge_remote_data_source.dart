import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/friend_challenge.dart';
import '../../models/friend_challenge_model.dart';

/// Friend challenges: list, create, invite, answer invitations, nudge, report and rematch.
@lazySingleton
class FriendChallengeRemoteDataSource {
  final http.Client _client;
  const FriendChallengeRemoteDataSource(this._client);

  static const _base = '${ApiConstants.baseUrl}/api/v1/public/member/daily-challenges/friends';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<FriendChallengeList> list() async => FriendChallengeModel.list(_data(await _send('GET', '', 'cargar tus retos')));

  Future<FriendChallengeDetail> detail(int id) async =>
      FriendChallengeModel.detail(_data(await _send('GET', '/$id', 'cargar el reto')));

  Future<FriendChallengeDetail> create(FriendChallengeDraft draft, List<int> memberIds, List<int> captainIds) async =>
      FriendChallengeModel.detail(_data(await _send('POST', '', 'crear el reto', FriendChallengeModel.draftJson(draft, memberIds, captainIds))));

  Future<List<FriendCandidate>> search(String q, {int? challengeId, bool network = false}) async {
    final query = Uri(queryParameters: {
      'q': q,
      if (challengeId != null) 'challenge_id': '$challengeId',
      'scope': network ? 'network' : 'church',
    }).query;
    final body = await _send('GET', '/members?$query', 'buscar miembros');
    return (body['data'] is List ? (body['data'] as List).whereType<Map<String, dynamic>>() : const <Map<String, dynamic>>[])
        .map(FriendChallengeModel.candidate)
        .toList();
  }

  Future<FriendChallengeDetail> invite(int id, List<int> memberIds, {bool asCaptains = false}) async => FriendChallengeModel.detail(
        _data(await _send('POST', '/$id/invitations', 'enviar las invitaciones', {'member_ids': memberIds, 'as_captains': asCaptains})),
      );

  Future<FriendChallengeDetail?> respond(int id, {required bool accept, String? teamName}) async {
    final body = await _send('POST', '/$id/respond', 'responder la invitación', {
      'accept': accept,
      if (teamName != null && teamName.trim().isNotEmpty) 'team_name': teamName.trim(),
    });
    return body['data'] is Map<String, dynamic> ? FriendChallengeModel.detail(body['data'] as Map<String, dynamic>) : null;
  }

  Future<void> leave(int id) => _send('POST', '/$id/leave', 'salir del reto');

  Future<FriendChallengeDetail> nudge(int id, int memberId) async =>
      FriendChallengeModel.detail(_data(await _send('POST', '/$id/nudges/$memberId', 'dar el empujón')));

  Future<void> report(int id, {int? teamId}) => _send('POST', '/$id/reports', 'enviar el reporte', {if (teamId != null) 'team_id': teamId});

  Future<FriendChallengeDetail> rematch(int id) async =>
      FriendChallengeModel.detail(_data(await _send('POST', '/$id/rematch', 'crear la revancha')));

  Future<Map<String, dynamic>> _send(String method, String path, String action, [Map<String, dynamic>? body]) async {
    try {
      final request = http.Request(method, Uri.parse('$_base$path'))..headers.addAll(_headers);
      if (body != null) request.body = jsonEncode(body);
      final response = await http.Response.fromStream(await _client.send(request));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body) as Map<String, dynamic>;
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
        throw ForbiddenFailure(message ?? 'No puedes hacer esto en este reto.');
      case 404:
        throw NotFoundFailure(message ?? 'El reto no está disponible.');
      case 409:
      case 422:
        throw ValidationFailure(message ?? 'No se pudo $action.');
      case 429:
        throw const TooManyRequestsFailure();
    }
    throw ServerFailure(message ?? 'Error ${response.statusCode} al $action.');
  }
}
