import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/member_contact_field.dart';
import '../../../domain/entities/member_profile_changes.dart';
import '../../../domain/entities/member_settings.dart';
import '../../models/member_settings_model.dart';

@lazySingleton
class MemberSettingsRemoteDataSource {
  final http.Client _client;
  const MemberSettingsRemoteDataSource(this._client);

  static const _base = '${ApiConstants.baseUrl}/api/v1/public/member';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<MemberFullProfileModel> getProfile({required int memberId}) async {
    try {
      final uri = Uri.parse(
        '$_base/profile',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        return MemberFullProfileModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      _throwForStatus(response, 'cargar tu perfil');
    } on Failure {
      rethrow;
    } on FormatException {
      throw const ServerFailure('Respuesta inválida del servidor.');
    } on TypeError {
      throw const ServerFailure('Error al procesar los datos del servidor.');
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<MemberFullProfileModel> updateProfile({
    required int memberId,
    required MemberProfileChanges changes,
  }) async {
    try {
      final response = await _client.patch(
        Uri.parse('$_base/profile'),
        headers: _headers,
        body: jsonEncode({'member_id': memberId, ..._profilePayload(changes)}),
      );
      if (response.statusCode == 200) {
        return MemberFullProfileModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      _throwForStatus(response, 'actualizar tu perfil');
    } on Failure {
      rethrow;
    } on FormatException {
      throw const ServerFailure('Respuesta inválida del servidor.');
    } on TypeError {
      throw const ServerFailure('Error al procesar los datos del servidor.');
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  /// Empty text becomes null so the server clears the field.
  Map<String, dynamic> _profilePayload(MemberProfileChanges c) {
    String? clean(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
    final payload = <String, dynamic>{
      if (clean(c.firstName) != null) 'first_name': clean(c.firstName),
      if (clean(c.lastName) != null) 'last_name': clean(c.lastName),
      if (c.address != null) 'address': clean(c.address),
      if (c.city != null) 'city': clean(c.city),
      if (c.birthDate != null) 'birth_date': clean(c.birthDate),
      if (c.baptismDate != null) 'baptism_date': clean(c.baptismDate),
      if (c.gender != null) 'gender': clean(c.gender),
      if (c.maritalStatus != null) 'marital_status': clean(c.maritalStatus),
      if (c.occupation != null) 'occupation': clean(c.occupation),
      'church_id': ?c.churchId,
    };
    final name = clean(c.emergencyContact);
    final phone = clean(c.emergencyContactPhone);
    final relationship = clean(c.emergencyContactRelationship);
    if (c.emergencyContact != null ||
        c.emergencyContactPhone != null ||
        c.emergencyContactRelationship != null) {
      payload['emergency_contact'] =
          name == null && phone == null && relationship == null
              ? null
              : {'name': name, 'phone': phone, 'relationship': relationship};
    }
    return payload;
  }

  /// Sends a code that confirms the new email or phone; returns the change id.
  Future<String> requestContactChange({
    required MemberContactField field,
    required String value,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/profile/contact/request-code'),
        headers: _headers,
        body: jsonEncode({'field': field.apiValue, 'value': value.trim()}),
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return (body['data'] as Map<String, dynamic>)['change_id'] as String;
      }
      _throwForStatus(response, 'enviar el código', unauthorized: _signInAgain);
    } on Failure {
      rethrow;
    } on FormatException {
      throw const ServerFailure('Respuesta inválida del servidor.');
    } on TypeError {
      throw const ServerFailure('Error al procesar los datos del servidor.');
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<MemberFullProfileModel> confirmContactChange({
    required String changeId,
    required String code,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/profile/contact/verify'),
        headers: _headers,
        body: jsonEncode({'change_id': changeId, 'code': code.trim()}),
      );
      if (response.statusCode == 200) {
        return MemberFullProfileModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      _throwForStatus(response, 'confirmar el código', unauthorized: _signInAgain);
    } on Failure {
      rethrow;
    } on FormatException {
      throw const ServerFailure('Respuesta inválida del servidor.');
    } on TypeError {
      throw const ServerFailure('Error al procesar los datos del servidor.');
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  static const _signInAgain =
      'Vuelve a iniciar sesión con tu código para cambiar estos datos.';

  Future<MemberPreferencesModel> updatePreferences({
    required int memberId,
    required MemberPreferences preferences,
  }) async {
    try {
      final response = await _client.put(
        Uri.parse('$_base/profile/preferences'),
        headers: _headers,
        body: jsonEncode({
          'member_id': memberId,
          'notify_push': preferences.notifyPush,
          'notify_whatsapp': preferences.notifyWhatsapp,
          'notify_email': preferences.notifyEmail,
          'show_birthday_in_community': preferences.showBirthdayInCommunity,
          'show_in_challenge_ranking': preferences.showInChallengeRanking,
          'accept_direct_messages': preferences.acceptDirectMessages,
          'preferred_language': preferences.preferredLanguage,
        }),
      );
      if (response.statusCode == 200) {
        return MemberPreferencesModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      _throwForStatus(response, 'guardar tus preferencias');
    } on Failure {
      rethrow;
    } on FormatException {
      throw const ServerFailure('Respuesta inválida del servidor.');
    } on TypeError {
      throw const ServerFailure('Error al procesar los datos del servidor.');
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<MemberFamilyModel> addFamilyMember({
    required int memberId,
    required String targetDocumentNumber,
    required String relationship,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/family/members'),
        headers: _headers,
        body: jsonEncode({
          'member_id': memberId,
          'target_document_number': targetDocumentNumber,
          'relationship': relationship,
        }),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return MemberFamilyModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      _throwForStatus(response, 'agregar familiar');
    } on Failure {
      rethrow;
    } on FormatException {
      throw const ServerFailure('Respuesta inválida del servidor.');
    } on TypeError {
      throw const ServerFailure('Error al procesar los datos del servidor.');
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<void> removeFamilyMember({
    required int familyMemberId,
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/family/members/$familyMemberId',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.delete(uri, headers: _headers);
      if (response.statusCode == 200) return;
      _throwForStatus(response, 'quitar familiar');
    } on Failure {
      rethrow;
    } on FormatException {
      throw const ServerFailure('Respuesta inválida del servidor.');
    } on TypeError {
      throw const ServerFailure('Error al procesar los datos del servidor.');
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Never _throwForStatus(
    http.Response response,
    String action, {
    String? unauthorized,
  }) {
    final decoded = _tryDecode(response.body);
    final message = decoded?['message'] as String?;
    if (response.statusCode == 401 && unauthorized != null) {
      throw ForbiddenFailure(unauthorized);
    }
    if (response.statusCode == 422) {
      throw ValidationFailure(message ?? 'Datos inválidos al $action.');
    }
    if (response.statusCode == 403) {
      throw ForbiddenFailure(
        message ?? 'No tienes permiso para realizar esta acción.',
      );
    }
    if (response.statusCode == 404) {
      throw NotFoundFailure(message ?? 'No encontrado.');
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
