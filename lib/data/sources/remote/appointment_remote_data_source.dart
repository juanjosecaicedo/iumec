import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/appointment.dart';
import '../../../domain/entities/booked_slot.dart';
import '../../../domain/entities/create_appointment_params.dart';
import '../../../domain/entities/member_profile.dart';
import '../../models/appointment_category_model.dart';
import '../../models/appointment_model.dart';
import '../../models/appointment_page_model.dart';
import '../../models/member_profile_model.dart';

@lazySingleton
class AppointmentRemoteDataSource {
  final http.Client _client;
  const AppointmentRemoteDataSource(this._client);

  static const _base =
      '${ApiConstants.baseUrl}/api/v1/public/member/appointments';
  static const lookup = '${ApiConstants.baseUrl}/api/v1/public/member/lookup';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<MemberProfile> lookupMember(String documentNumber) async {
    try {
      final uri = Uri.parse(
        lookup,
      ).replace(queryParameters: {'document_number': documentNumber});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return MemberProfileModel.fromJson(body);
      }
      if (response.statusCode == 404) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        throw NotFoundFailure(
          body['message'] as String? ??
              'No se encontró ningún miembro con ese número de documento.',
        );
      }
      if (response.statusCode == 429) {
        throw const TooManyRequestsFailure();
      }
      throw ServerFailure('Error ${response.statusCode} al buscar el miembro.');
    } on NotFoundFailure {
      rethrow;
    } on TooManyRequestsFailure {
      rethrow;
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<AppointmentPageModel> getAppointments({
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
        return AppointmentPageModel.fromJson(body, memberId: memberId);
      }
      throw ServerFailure('Error ${response.statusCode} al cargar las citas.');
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<AppointmentModel> getAppointmentDetail({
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
        return AppointmentModel.fromJson(data, memberId: memberId);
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

  Future<AppointmentModel> createAppointment(
    CreateAppointmentParams params,
  ) async {
    try {
      String fmt(DateTime dt) {
        final y = dt.year.toString().padLeft(4, '0');
        final mo = dt.month.toString().padLeft(2, '0');
        final d = dt.day.toString().padLeft(2, '0');
        final h = dt.hour.toString().padLeft(2, '0');
        final mi = dt.minute.toString().padLeft(2, '0');
        return '$y-$mo-$d $h:$mi:00';
      }

      final body = {
        'member_id': params.memberId,
        'appointment_category_id': params.appointmentCategoryId,
        'type': params.type,
        'scheduled_at': fmt(params.scheduledAt),
        if (params.notes != null) 'notes': params.notes,
        if (params.location != null) 'location': params.location,
        if (params.meetingLink != null) 'meeting_link': params.meetingLink,
      };

      final response = await _client.post(
        Uri.parse(_base),
        headers: _headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 201) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data =
            json['appointment'] as Map<String, dynamic>? ??
            json['data'] as Map<String, dynamic>? ??
            json;
        return AppointmentModel.fromJson(data, memberId: params.memberId);
      }
      if (response.statusCode == 422) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final errors = json['errors'] as Map<String, dynamic>? ?? {};
        final fieldErrors = errors.map(
          (k, v) => MapEntry(k, (v as List).map((e) => e.toString()).toList()),
        );
        final firstMsg = fieldErrors.values.isNotEmpty
            ? fieldErrors.values.first.first
            : 'Error de validación.';
        throw ValidationFailure(firstMsg, fieldErrors: fieldErrors);
      }
      throw ServerFailure('Error ${response.statusCode} al crear la cita.');
    } on ValidationFailure {
      rethrow;
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<AppointmentModel> cancelAppointment({
    required int id,
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/$id/cancel',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.delete(uri, headers: _headers);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data =
            json['appointment'] as Map<String, dynamic>? ??
            json['data'] as Map<String, dynamic>? ??
            json;
        return AppointmentModel.fromJson(data, memberId: memberId);
      }
      if (response.statusCode == 403) {
        throw const ForbiddenFailure();
      }
      if (response.statusCode == 422) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final errors = json['errors'] as Map<String, dynamic>? ?? {};
        final msg = errors.values.isNotEmpty
            ? (errors.values.first as List).first.toString()
            : 'No se puede cancelar esta cita.';
        throw ValidationFailure(msg);
      }
      throw ServerFailure('Error ${response.statusCode} al cancelar la cita.');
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

  Future<AppointmentModel> rescheduleAppointment({
    required int id,
    required int memberId,
    required DateTime scheduledAt,
  }) async {
    try {
      String fmt(DateTime dt) {
        final y = dt.year.toString().padLeft(4, '0');
        final mo = dt.month.toString().padLeft(2, '0');
        final d = dt.day.toString().padLeft(2, '0');
        final h = dt.hour.toString().padLeft(2, '0');
        final mi = dt.minute.toString().padLeft(2, '0');
        return '$y-$mo-$d $h:$mi:00';
      }

      final response = await _client.patch(
        Uri.parse('$_base/$id/reschedule'),
        headers: _headers,
        body: jsonEncode({
          'member_id': memberId,
          'scheduled_at': fmt(scheduledAt),
        }),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data =
            json['appointment'] as Map<String, dynamic>? ??
            json['data'] as Map<String, dynamic>? ??
            json;
        return AppointmentModel.fromJson(data, memberId: memberId);
      }
      if (response.statusCode == 403) {
        throw const ForbiddenFailure();
      }
      if (response.statusCode == 422) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final errors = json['errors'] as Map<String, dynamic>? ?? {};
        final msg = errors.values.isNotEmpty
            ? (errors.values.first as List).first.toString()
            : (json['message'] as String? ?? 'No se puede reprogramar esta cita.');
        throw ValidationFailure(msg);
      }
      throw ServerFailure('Error ${response.statusCode} al reprogramar la cita.');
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

  Future<List<AppointmentCategory>> getAvailableCategories() async {
    try {
      final uri = Uri.parse(
        '$_base/available-categories',
      ).replace(queryParameters: {'per_page': '100'});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as List<dynamic>? ?? [];
        return data
            .map(
              (e) => FullAppointmentCategoryModel.fromJson(
                e as Map<String, dynamic>,
              ),
            )
            .toList();
      }
      throw ServerFailure(
        'Error ${response.statusCode} al cargar las categorías.',
      );
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<AvailableSlotsResult> getAvailableSlots({
    required String date,
    int? assigneeId,
  }) async {
    try {
      final params = <String, String>{'date': date};
      if (assigneeId != null) params['assignee_id'] = assigneeId.toString();
      final uri = Uri.parse(
        '$_base/available-slots',
      ).replace(queryParameters: params);
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>? ?? {};
        final booked = (data['booked'] as List<dynamic>? ?? []).map((s) {
          final m = s as Map<String, dynamic>;
          final raw = m['scheduled_at'] as String? ?? '';
          return BookedSlot(
            appointmentId: (m['appointment_id'] as num?)?.toInt() ?? 0,
            assigneeId: (m['assignee_id'] as num?)?.toInt(),
            scheduledAt:
                DateTime.tryParse(raw.replaceFirst(' ', 'T')) ?? DateTime.now(),
            status: m['status'] as String? ?? '',
          );
        }).toList();
        return AvailableSlotsResult(
          date: data['date'] as String? ?? date,
          booked: booked,
        );
      }
      throw ServerFailure('Error ${response.statusCode} al cargar los slots.');
    } on ServerFailure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }
}
