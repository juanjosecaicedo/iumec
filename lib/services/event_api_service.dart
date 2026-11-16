import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../core/errors/failures.dart';
import '../domain/entities/church_planning_result.dart';
import '../domain/entities/my_event_registration.dart';
import '../domain/entities/public_event.dart';
import '../domain/entities/public_registration_response.dart';

@lazySingleton
class EventApiService {
  final http.Client _client;

  EventApiService(this._client);

  static const Map<String, String> _headers = {
    'Accept': 'application/vnd.api+json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  /// Obten los eventos públicos desde `/api/v1/public/events`
  Future<List<PublicEvent>> fetchPublicEvents({
    int page = 1,
    int perPage = 15,
    int? churchId,
    String? search,
    String? targetAudience,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (churchId != null) 'church_id': churchId.toString(),
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (targetAudience != null && targetAudience.trim().isNotEmpty)
          'target_audience': targetAudience.trim(),
      };

      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/api/v1/public/events',
      ).replace(queryParameters: queryParams);

      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final List<dynamic> dataList = body['data'] is List ? body['data'] : [];
        return dataList
            .map((item) => PublicEvent.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      throw ServerFailure(
        'Error ${response.statusCode} al cargar eventos públicos.',
      );
    } on ServerFailure {
      rethrow;
    } catch (e) {
      throw NetworkFailure(
        'Error de red al consultar eventos: ${e.toString()}',
      );
    }
  }

  /// Consultar las suscripciones/inscripciones a eventos por número de documento en `/api/v1/public/event-registrations`
  Future<List<MyEventRegistration>> fetchMemberEventRegistrations(
    String documentNumber,
  ) async {
    try {
      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/api/v1/public/event-registrations',
      ).replace(queryParameters: {'document_number': documentNumber.trim()});

      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final List<dynamic> dataList = body['data'] is List ? body['data'] : [];
        return dataList
            .map((item) => MyEventRegistration.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      throw ServerFailure(
        'Error ${response.statusCode} al consultar las inscripciones.',
      );
    } on ServerFailure {
      rethrow;
    } catch (e) {
      throw NetworkFailure(
        'Error de conexión al consultar las inscripciones: ${e.toString()}',
      );
    }
  }

  Future<MyEventRegistration> cancelEventRegistration({
    required int registrationId,
    required String documentNumber,
  }) async {
    try {
      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/api/v1/public/member/event-registrations/$registrationId/cancel',
      ).replace(queryParameters: {'document_number': documentNumber.trim()});
      final response = await _client.delete(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? body;
        return MyEventRegistration.fromJson(data);
      }
      if (response.statusCode == 403) {
        throw const ForbiddenFailure();
      }
      if (response.statusCode == 422) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        throw ValidationFailure(
          body['message'] as String? ?? 'No se puede cancelar esta inscripción.',
        );
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cancelar la inscripción.',
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  /// Buscar miembro por número de documento en `/api/v1/public/member/lookup`
  Future<Map<String, dynamic>> lookupMemberByDocument(
    String documentNumber,
  ) async {
    try {
      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/api/v1/public/member/lookup',
      ).replace(queryParameters: {'document_number': documentNumber.trim()});

      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (body['data'] != null) {
          final data = body['data'];
          if (data is Map<String, dynamic>) {
            final attrs = data['attributes'] is Map
                ? data['attributes'] as Map<String, dynamic>
                : data;
            return {
              'id': data['id'] ?? attrs['id'],
              'full_name':
                  attrs['full_name'] ??
                  attrs['name'] ??
                  '${attrs['first_name'] ?? ''} ${attrs['last_name'] ?? ''}'
                      .trim(),
              'email': attrs['email'],
              'document_number': attrs['document_number'] ?? documentNumber,
              'phone': attrs['phone'] ?? attrs['mobile_phone'],
            };
          }
        } else if (body['full_name'] != null || body['name'] != null) {
          return body;
        }
        throw const ServerFailure('No se encontraron los datos del miembro.');
      } else if (response.statusCode == 404) {
        throw const ServerFailure(
          'No se encontró ningún miembro registrado con ese documento.',
        );
      }

      throw ServerFailure(
        'Error ${response.statusCode} al buscar el documento.',
      );
    } on ServerFailure {
      rethrow;
    } catch (e) {
      throw NetworkFailure(
        'Error de conexión al consultar el documento: ${e.toString()}',
      );
    }
  }

  /// Registrar asistencia/inscripción al evento en `/api/v1/public/events/$eventId/register`
  Future<PublicRegistrationResponse> registerForEvent(
    int eventId,
    Map<String, dynamic> payload,
  ) async {
    try {
      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/api/v1/public/events/$eventId/register',
      );

      final response = await _client.post(
        uri,
        headers: _headers,
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return PublicRegistrationResponse.fromJson(body);
      } else {
        String errorMessage =
            'Error ${response.statusCode} al realizar la inscripción.';
        try {
          final body = jsonDecode(response.body) as Map<String, dynamic>;
          if (body['message'] != null) {
            errorMessage = body['message'].toString();
          } else if (body['errors'] != null) {
            errorMessage = body['errors'].toString();
          }
        } catch (_) {}
        throw ServerFailure(errorMessage);
      }
    } on ServerFailure {
      rethrow;
    } catch (e) {
      throw NetworkFailure(
        'Error de red al completar la inscripción: ${e.toString()}',
      );
    }
  }

  /// Consultar la planeación de eventos de una iglesia para el miembro en `/api/v1/public/churches/$churchId/planning`
  Future<ChurchPlanningResult> fetchChurchPlanning({
    required int churchId,
    required String documentNumber,
    int? year,
    int? month,
  }) async {
    try {
      final queryParams = <String, String>{
        'document_number': documentNumber.trim(),
        if (year != null) 'year': year.toString(),
        if (month != null) 'month': month.toString(),
      };

      final uri = Uri.parse(
        '${ApiConstants.baseUrl}/api/v1/public/churches/$churchId/planning',
      ).replace(queryParameters: queryParams);

      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return ChurchPlanningResult.fromJson(body);
      } else if (response.statusCode == 403) {
        String msg = 'El miembro no pertenece a esta iglesia.';
        try {
          final body = jsonDecode(response.body) as Map<String, dynamic>;
          if (body['message'] != null) msg = body['message'].toString();
        } catch (_) {}
        return ChurchPlanningResult(enabled: false, message: msg);
      }

      String errorMsg = 'Error ${response.statusCode} al obtener la planeación de la iglesia.';
      try {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (body['message'] != null) errorMsg = body['message'].toString();
      } catch (_) {}
      throw ServerFailure(errorMsg);
    } on ServerFailure {
      rethrow;
    } catch (e) {
      throw NetworkFailure(
        'Error de conexión al consultar la planeación: ${e.toString()}',
      );
    }
  }
}
