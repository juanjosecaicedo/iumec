import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/small_group.dart';
import '../../models/small_group_model.dart';

@lazySingleton
class SmallGroupRemoteDataSource {
  final http.Client _client;
  const SmallGroupRemoteDataSource(this._client);

  static const _base =
      '${ApiConstants.baseUrl}/api/v1/public/member/small-groups';

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-Public-Api-Key': ApiConstants.publicApiKey,
  };

  Future<SmallGroupPageModel> getSmallGroups({
    required int memberId,
    bool mine = false,
    String? category,
    String? meetingDay,
    String? search,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final query = <String, String>{
        'member_id': memberId.toString(),
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (mine) 'mine': '1',
        if (category != null && category.isNotEmpty) 'category': category,
        if (meetingDay != null && meetingDay.isNotEmpty)
          'meeting_day': meetingDay,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      };
      final uri = Uri.parse(_base).replace(queryParameters: query);
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        return SmallGroupPageModel.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      _throwForStatus(response, 'cargar las células');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<SmallGroupModel> getSmallGroupDetail({
    required int smallGroupId,
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/$smallGroupId',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return SmallGroupModel.fromJson(
          body['data'] as Map<String, dynamic>? ?? body,
        );
      }
      _throwForStatus(response, 'cargar la célula');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<SmallGroupModel> joinSmallGroup({
    required int smallGroupId,
    required int memberId,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/$smallGroupId/join'),
        headers: _headers,
        body: jsonEncode({'member_id': memberId}),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return SmallGroupModel.fromJson(
          body['data'] as Map<String, dynamic>? ?? body,
        );
      }
      _throwForStatus(response, 'unirte a la célula');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<void> leaveSmallGroup({
    required int smallGroupId,
    required int memberId,
  }) async {
    try {
      final uri = Uri.parse(
        '$_base/$smallGroupId/leave',
      ).replace(queryParameters: {'member_id': memberId.toString()});
      final response = await _client.delete(uri, headers: _headers);
      if (response.statusCode == 200) return;
      _throwForStatus(response, 'salir de la célula');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<void> approveMember({
    required int smallGroupId,
    required int targetMemberId,
    required int memberId,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/$smallGroupId/members/$targetMemberId/approve'),
        headers: _headers,
        body: jsonEncode({'member_id': memberId}),
      );
      if (response.statusCode == 200) return;
      _throwForStatus(response, 'aprobar la solicitud');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  Future<SmallGroupSessionItemModel> recordSession(
    RecordSmallGroupSessionParams params,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse('$_base/${params.smallGroupId}/sessions'),
        headers: _headers,
        body: jsonEncode({
          'member_id': params.memberId,
          'date': params.date,
          'topic': params.topic,
          if (params.notes != null && params.notes!.trim().isNotEmpty)
            'notes': params.notes!.trim(),
          'visitors_count': params.visitorsCount,
          'attendances': params.attendances,
        }),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return SmallGroupSessionItemModel.fromJson(
          body['data'] as Map<String, dynamic>? ?? body,
        );
      }
      _throwForStatus(response, 'registrar la sesión');
    } on Failure {
      rethrow;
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
      throw NotFoundFailure(message ?? 'Célula no encontrada.');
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
