import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../models/prayer_request_model.dart';
import '../../models/prayer_wall_models.dart';

/// Settings, "pray now" queue, updates, encouragements and renewal of the prayer wall.
@lazySingleton
class PrayerWallRemoteDataSource {
  final http.Client _client;
  const PrayerWallRemoteDataSource(this._client);

  static const _base = '${ApiConstants.baseUrl}/api/v1/public/member/prayer-requests';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<PrayerWallSettingsModel> getSettings(int memberId) async =>
      PrayerWallSettingsModel.fromJson(await _get('settings', {'member_id': '$memberId'}));

  Future<PrayQueueModel> getQueue(int memberId, {int limit = 20}) async =>
      PrayQueueModel.fromJson(await _get('pray-queue', {'member_id': '$memberId', 'limit': '$limit'}));

  Future<List<PrayerRequestUpdateModel>> getUpdates(int id, int memberId) async =>
      _list(await _get('$id/updates', {'member_id': '$memberId'}), PrayerRequestUpdateModel.fromJson);

  Future<List<PrayerEncouragementModel>> getEncouragements(int id, int memberId) async =>
      _list(await _get('$id/encouragements', {'member_id': '$memberId'}), PrayerEncouragementModel.fromJson);

  Future<PrayerRequestUpdateModel> postUpdate(int id, int memberId, String body) async =>
      PrayerRequestUpdateModel.fromJson(_data(await _post('$id/updates', {'member_id': memberId, 'body': body})));

  Future<PrayerEncouragementModel> postEncouragement(int id, int memberId, String body) async =>
      PrayerEncouragementModel.fromJson(
        _data(await _post('$id/encouragements', {'member_id': memberId, 'body': body})),
      );

  Future<PrayerRequestModel> renew(int id, int memberId) async =>
      PrayerRequestModel.fromJson(_data(await _post('$id/renew', {'member_id': memberId})));

  Future<PrayerRequestModel> archive(int id, int memberId) async =>
      PrayerRequestModel.fromJson(_data(await _post('$id/archive', {'member_id': memberId})));

  Future<Map<String, dynamic>> _get(String path, Map<String, String> query) => _send(
        () => _client.get(Uri.parse('$_base/$path').replace(queryParameters: query), headers: _headers),
      );

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) => _send(
        () => _client.post(Uri.parse('$_base/$path'), headers: _headers, body: jsonEncode(body)),
      );

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() request) async {
    late final http.Response response;
    try {
      response = await request();
    } catch (_) {
      throw const NetworkFailure();
    }
    final decoded = _tryDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) return decoded ?? const {};
    final message = decoded?['message'] as String?;
    switch (response.statusCode) {
      case 422:
        final errors = (decoded?['errors'] as Map<String, dynamic>? ?? {}).map(
          (k, v) => MapEntry(k, (v as List<dynamic>).map((e) => e.toString()).toList()),
        );
        throw ValidationFailure(message ?? 'Datos inválidos.', fieldErrors: errors);
      case 403:
        throw ForbiddenFailure(message ?? 'No tienes permiso para realizar esta acción.');
      case 404:
        throw NotFoundFailure(message ?? 'Petición de oración no encontrada.');
      case 429:
        throw const TooManyRequestsFailure();
    }
    throw ServerFailure(message ?? 'Error ${response.statusCode}.');
  }

  Map<String, dynamic> _data(Map<String, dynamic> body) =>
      body['data'] is Map<String, dynamic> ? body['data'] as Map<String, dynamic> : body;

  List<T> _list<T>(Map<String, dynamic> body, T Function(Map<String, dynamic>) parse) =>
      ((body['data'] as List<dynamic>?) ?? const []).whereType<Map<String, dynamic>>().map(parse).toList();

  Map<String, dynamic>? _tryDecode(String raw) {
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
