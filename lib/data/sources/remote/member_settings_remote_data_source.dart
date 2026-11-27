import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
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
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? address,
    String? birthDate,
    String? gender,
    String? maritalStatus,
    String? emergencyContact,
    String? emergencyContactPhone,
    String? emergencyContactRelationship,
  }) async {
    try {
      final payload = <String, dynamic>{
        'member_id': memberId,
        if (firstName != null && firstName.trim().isNotEmpty)
          'first_name': firstName.trim(),
        if (lastName != null && lastName.trim().isNotEmpty)
          'last_name': lastName.trim(),
        'email': ?email,
        'phone': ?phone,
        'address': ?address,
        'birth_date': ?birthDate,
        'gender': ?gender,
        'marital_status': ?maritalStatus,
      };

      if (emergencyContact != null ||
          emergencyContactPhone != null ||
          emergencyContactRelationship != null) {
        final name = emergencyContact?.trim();
        final contactPhone = emergencyContactPhone?.trim();
        final relationship = emergencyContactRelationship?.trim();
        final hasAny = (name != null && name.isNotEmpty) ||
            (contactPhone != null && contactPhone.isNotEmpty) ||
            (relationship != null && relationship.isNotEmpty);
        payload['emergency_contact'] = hasAny
            ? {
                'name': (name != null && name.isNotEmpty) ? name : null,
                'phone': (contactPhone != null && contactPhone.isNotEmpty)
                    ? contactPhone
                    : null,
                'relationship':
                    (relationship != null && relationship.isNotEmpty)
                        ? relationship
                        : null,
              }
            : null;
      }

      final response = await _client.patch(
        Uri.parse('$_base/profile'),
        headers: _headers,
        body: jsonEncode(payload),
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
