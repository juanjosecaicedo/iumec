import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/kids/kid_pickup_person.dart';
import '../../../domain/entities/kids/new_kid.dart';
import 'member_api_client.dart';

/// Kids check-in of the member app: children, pre-check-in, calls and authorized people.
@lazySingleton
class KidsCheckinRemoteDataSource {
  final http.Client _client;
  final MemberApiClient _api;
  KidsCheckinRemoteDataSource(this._client) : _api = MemberApiClient(_client);

  static const _path = '/kids';

  Map<String, String> _q(int memberId) => {'member_id': '$memberId'};

  Future<Json> family(int memberId) => _api.get(_path, query: _q(memberId));

  Future<Json> addKid(int memberId, NewKid kid) => _api.post(_path, {
        'member_id': memberId,
        'first_name': kid.firstName,
        'last_name': kid.lastName,
        'birth_date': kid.birthDate.toIso8601String().substring(0, 10),
        'gender': kid.gender,
        'allergies': kid.allergies,
        'medical_notes': kid.medicalNotes,
      });

  Future<Json> updateCare(int memberId, int childId, String? allergies, String? medicalNotes) => _send(
        () => _client.put(
          Uri.parse('${MemberApiClient.base}$_path/$childId/care'),
          headers: _jsonHeaders,
          body: jsonEncode({'member_id': memberId, 'allergies': allergies, 'medical_notes': medicalNotes}),
        ),
      );

  Future<Json> services(int memberId) => _api.get('$_path/services', query: _q(memberId));

  Future<Json> preCheckin(int memberId, int serviceId, List<int> childIds) => _api.post('$_path/pre-checkin', {
        'member_id': memberId,
        'service_id': serviceId,
        'children': [for (final id in childIds) {'member_id': id}],
      });

  Future<Json> active(int memberId) => _api.get('$_path/active', query: _q(memberId));

  Future<Json> respondAlert(int memberId, int alertId, bool onMyWay) => _api.post(
        '$_path/alerts/$alertId/respond',
        {'member_id': memberId, 'response': onMyWay ? 'on_my_way' : 'unavailable'},
      );

  Future<Json> pickupPeople(int memberId) => _api.get('$_path/pickup-people', query: _q(memberId));

  Future<Json> removePickupPerson(int memberId, int personId) => _send(
        () => _client.delete(
          Uri.parse('${MemberApiClient.base}$_path/pickup-people/$personId').replace(queryParameters: _q(memberId)),
          headers: _jsonHeaders,
        ),
      );

  Uri photoUri(int memberId, int personId) =>
      Uri.parse('${MemberApiClient.base}$_path/pickup-people/$personId/photo').replace(queryParameters: _q(memberId));

  /// Sends a form with the photo the parent picked; used to add a person or replace a photo.
  Future<Json> upload(String path, Map<String, String> fields, KidPhoto photo) async {
    final request = http.MultipartRequest('POST', Uri.parse('${MemberApiClient.base}$_path/$path'))
      ..headers.addAll(photoHeaders)
      ..fields.addAll(fields)
      ..files.add(http.MultipartFile.fromBytes('photo', photo.bytes, filename: photo.name));
    return _send(() async => http.Response.fromStream(await _client.send(request).timeout(const Duration(minutes: 2))));
  }

  static const photoHeaders = {'Accept': 'application/json', 'X-Public-Api-Key': ApiConstants.publicApiKey};
  static const _jsonHeaders = {...photoHeaders, 'Content-Type': 'application/json'};

  Future<Json> _send(Future<http.Response> Function() request) async {
    late final http.Response response;
    try {
      response = await request();
    } catch (_) {
      throw const NetworkFailure();
    }
    final body = response.body.isEmpty ? null : jsonDecode(response.body);
    final json = body is Json ? body : const <String, dynamic>{};
    if (response.statusCode >= 200 && response.statusCode < 300) return json;
    final message = json['message'] as String?;
    if (response.statusCode == 422) throw ValidationFailure(message ?? 'Revisa los datos e inténtalo de nuevo.');
    if (response.statusCode == 403) throw ForbiddenFailure(message ?? 'No tienes acceso a este contenido.');
    throw ServerFailure(message ?? 'Error ${response.statusCode}.');
  }
}

typedef Json = Map<String, dynamic>;
