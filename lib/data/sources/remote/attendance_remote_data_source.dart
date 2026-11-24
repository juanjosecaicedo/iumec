import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/create_attendance_params.dart';
import '../../models/attendance_model.dart';
import '../../models/attendance_page_model.dart';
import '../../models/attendance_summary_model.dart';
import '../../models/auto_attendance_context_model.dart';

@lazySingleton
class AttendanceRemoteDataSource {
  final http.Client _client;
  const AttendanceRemoteDataSource(this._client);

  static const _base =
      '${ApiConstants.baseUrl}/api/v1/public/member/attendances';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<AttendanceSummaryModel> getAttendanceSummary({
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/summary',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return AttendanceSummaryModel.fromJson(body);
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar el resumen de asistencia.',
      );
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<AutoAttendanceContextModel> getAutoAttendanceContext({
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/auto-context',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return AutoAttendanceContextModel.fromJson(body);
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar el contexto de asistencia automática.',
      );
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<AutoAttendanceCheckInResultModel> autoCheckIn({
    required int memberId,
    required double latitude,
    required double longitude,
    int? serviceId,
    int? eventId,
  }) async {
    try {
      final body = {
        'member_id': memberId,
        'latitude': latitude,
        'longitude': longitude,
        'service_id': ?serviceId,
        'event_id': ?eventId,
      };
      final response = await _client.post(
        Uri.parse('$_base/auto-check-in'),
        headers: _headers,
        body: jsonEncode(body),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return AutoAttendanceCheckInResultModel.fromJson(json);
      }
      if (response.statusCode == 422) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        throw ValidationFailure(
          json['message'] as String? ?? 'Error de validación.',
        );
      }
      throw ServerFailure(
        'Error ${response.statusCode} al procesar asistencia automática.',
      );
    } on ValidationFailure {
      rethrow;
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<List<PendingEventModel>> getPendingEvents({
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/pending-events',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as List<dynamic>? ?? [];
        return data
            .map((e) => PendingEventModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar los eventos pendientes.',
      );
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<List<PendingServiceModel>> getPendingServices({
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/pending-services',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as List<dynamic>? ?? [];
        return data
            .map(
              (e) => PendingServiceModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar los servicios pendientes.',
      );
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<AttendancePageModel> getAttendances({
    required int memberId,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final uri = Uri.parse(_base).replace(
        queryParameters: {
          'member_id': memberId.toString(),
          'page': page.toString(),
          'per_page': perPage.toString(),
        },
      );
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return AttendancePageModel.fromJson(body);
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar el historial de asistencia.',
      );
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<AttendanceModel> getAttendanceDetail({
    required int id,
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/$id',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? body;
        return AttendanceModel.fromJson(data);
      }
      if (response.statusCode == 403) {
        throw const ForbiddenFailure();
      }
      if (response.statusCode == 404) {
        throw const NotFoundFailure(
          'No se encontró la asistencia solicitada.',
        );
      }
      throw ServerFailure('Error ${response.statusCode} al cargar el detalle.');
    } on ForbiddenFailure {
      rethrow;
    } on NotFoundFailure {
      rethrow;
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<AttendanceModel> createAttendance(
    CreateAttendanceParams params,
  ) async {
    try {
      String fmtDate(DateTime dt) {
        final y = dt.year.toString().padLeft(4, '0');
        final mo = dt.month.toString().padLeft(2, '0');
        final d = dt.day.toString().padLeft(2, '0');
        return '$y-$mo-$d';
      }

      final body = {
        'member_id': params.memberId,
        if (params.eventId != null) 'event_id': params.eventId,
        if (params.serviceId != null) 'service_id': params.serviceId,
        if (params.date != null) 'date': fmtDate(params.date!),
      };

      final response = await _client.post(
        Uri.parse(_base),
        headers: _headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data =
            json['attendance'] as Map<String, dynamic>? ??
            json['data'] as Map<String, dynamic>? ??
            json;
        return AttendanceModel.fromJson(data);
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
      if (response.statusCode == 403) {
        throw const ForbiddenFailure();
      }
      throw ServerFailure(
        'Error ${response.statusCode} al registrar la asistencia.',
      );
    } on ValidationFailure {
      rethrow;
    } on ForbiddenFailure {
      rethrow;
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}
