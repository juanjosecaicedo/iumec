import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/create_volunteer_enrollment_params.dart';
import '../../models/volunteer_enrollment_model.dart';
import '../../models/volunteer_enrollment_page_model.dart';
import '../../models/volunteer_opportunity_model.dart';
import '../../models/volunteer_opportunity_page_model.dart';

@lazySingleton
class VolunteerRemoteDataSource {
  final http.Client _client;
  const VolunteerRemoteDataSource(this._client);

  static const _opportunitiesBase =
      '${ApiConstants.baseUrl}/api/v1/public/member/volunteer-opportunities';
  static const _enrollmentsBase =
      '${ApiConstants.baseUrl}/api/v1/public/member/volunteer-enrollments';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<VolunteerOpportunityPageModel> getOpportunities({
    required int memberId,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final uri = Uri.parse(_opportunitiesBase).replace(
        queryParameters: {
          'member_id': memberId.toString(),
          'page': page.toString(),
          'per_page': perPage.toString(),
        },
      );
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return VolunteerOpportunityPageModel.fromJson(body);
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar las oportunidades.',
      );
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<VolunteerOpportunityModel> getOpportunityDetail({
    required int id,
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_opportunitiesBase/$id',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? body;
        return VolunteerOpportunityModel.fromJson(data);
      }
      if (response.statusCode == 403) {
        throw const ForbiddenFailure();
      }
      throw ServerFailure('Error ${response.statusCode} al cargar el detalle.');
    } on ForbiddenFailure {
      rethrow;
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<VolunteerEnrollmentPageModel> getEnrollments({
    required int memberId,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final uri = Uri.parse(_enrollmentsBase).replace(
        queryParameters: {
          'member_id': memberId.toString(),
          'page': page.toString(),
          'per_page': perPage.toString(),
        },
      );
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return VolunteerEnrollmentPageModel.fromJson(body);
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar tus vinculaciones.',
      );
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<VolunteerEnrollmentModel> createEnrollment(
    CreateVolunteerEnrollmentParams params,
  ) async {
    try {
      final body = {
        'member_id': params.memberId,
        'volunteer_opportunity_id': params.volunteerOpportunityId,
        if (params.notes != null) 'notes': params.notes,
      };

      final response = await _client.post(
        Uri.parse(_enrollmentsBase),
        headers: _headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 201) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data =
            json['volunteer_enrollment'] as Map<String, dynamic>? ??
            json['data'] as Map<String, dynamic>? ??
            json;
        return VolunteerEnrollmentModel.fromJson(data);
      }
      if (response.statusCode == 404) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        throw NotFoundFailure(
          json['message'] as String? ?? 'No se encontró el recurso solicitado.',
        );
      }
      if (response.statusCode == 422) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final errors = json['errors'] as Map<String, dynamic>? ?? {};
        final fieldErrors = errors.map(
          (k, v) => MapEntry(k, (v as List).map((e) => e.toString()).toList()),
        );
        final firstMsg = fieldErrors.values.isNotEmpty
            ? fieldErrors.values.first.first
            : (json['message'] as String? ?? 'Error de validación.');
        throw ValidationFailure(firstMsg, fieldErrors: fieldErrors);
      }
      throw ServerFailure(
        'Error ${response.statusCode} al crear la vinculación.',
      );
    } on NotFoundFailure {
      rethrow;
    } on ValidationFailure {
      rethrow;
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<VolunteerEnrollmentModel> cancelEnrollment({
    required int id,
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_enrollmentsBase/$id/cancel',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.delete(uri, headers: _headers);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data =
            json['volunteer_enrollment'] as Map<String, dynamic>? ??
            json['data'] as Map<String, dynamic>? ??
            json;
        return VolunteerEnrollmentModel.fromJson(data);
      }
      if (response.statusCode == 403) {
        throw const ForbiddenFailure();
      }
      if (response.statusCode == 422) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final errors = json['errors'] as Map<String, dynamic>? ?? {};
        final msg = errors.values.isNotEmpty
            ? (errors.values.first as List).first.toString()
            : (json['message'] as String? ??
                  'No se puede cancelar esta vinculación.');
        throw ValidationFailure(msg);
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cancelar la vinculación.',
      );
    } on ForbiddenFailure {
      rethrow;
    } on ValidationFailure {
      rethrow;
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}
