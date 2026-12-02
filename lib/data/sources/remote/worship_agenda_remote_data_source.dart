import 'package:injectable/injectable.dart';
import '../../../core/utils/worship_date_format.dart';
import '../../../domain/entities/worship_assignment.dart';
import '../../models/worship_assignment_model.dart';
import '../../models/worship_unavailability_model.dart';
import 'worship_api.dart';

@lazySingleton
class WorshipAgendaRemoteDataSource {
  final WorshipApi _api;
  const WorshipAgendaRemoteDataSource(this._api);

  static const _perPage = 100;
  static const _maxPages = 10;

  List<Map<String, dynamic>> _items(Map<String, dynamic> body) {
    final data = body['data'];
    return data is List ? data.whereType<Map<String, dynamic>>().toList() : [];
  }

  /// Walks the pages so the member never misses a service.
  Future<List<WorshipAssignmentModel>> getAssignments({
    bool past = false,
  }) async {
    final result = <WorshipAssignmentModel>[];
    for (var page = 1; page <= _maxPages; page++) {
      final body = await _api.get(
        'worship/me/assignments',
        query: {
          'past': past ? '1' : '0',
          'page': '$page',
          'per_page': '$_perPage',
        },
      );
      result.addAll(_items(body).map(WorshipAssignmentModel.fromJson));
      final meta = body['meta'];
      final last = meta is Map ? int.tryParse('${meta['last_page']}') ?? 1 : 1;
      if (page >= last) break;
    }
    return result;
  }

  Future<WorshipAssignmentModel> respond(
    int id,
    WorshipAssignmentStatus status, {
    String? declineReason,
  }) async {
    final body = await _api.patch(
      'worship/me/assignments/$id',
      body: {
        'status': status.name,
        if (declineReason != null && declineReason.isNotEmpty)
          'decline_reason': declineReason,
      },
    );
    return WorshipAssignmentModel.fromJson(
      body['data'] as Map<String, dynamic>,
    );
  }

  Future<List<WorshipUnavailabilityModel>> getUnavailabilities() async {
    final body = await _api.get('worship/me/unavailabilities');
    return _items(body).map(WorshipUnavailabilityModel.fromJson).toList();
  }

  Future<WorshipUnavailabilityModel> createUnavailability({
    required DateTime startsAt,
    required DateTime endsAt,
    String? reason,
  }) async {
    final body = await _api.post(
      'worship/me/unavailabilities',
      body: {
        'starts_at': toWorshipApiDateTime(startsAt),
        'ends_at': toWorshipApiDateTime(endsAt),
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
    );
    return WorshipUnavailabilityModel.fromJson(
      body['data'] as Map<String, dynamic>,
    );
  }

  Future<void> deleteUnavailability(int id) =>
      _api.delete('worship/me/unavailabilities/$id');
}
