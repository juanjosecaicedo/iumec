import '../../core/utils/worship_date_format.dart';
import '../../domain/entities/worship_conflict.dart';
import '../../domain/entities/worship_availability.dart';
import 'worship_organize_json.dart';

abstract final class WorshipConflictModel {
  static DateTime? _date(dynamic v) {
    if (v is! String || v.trim().isEmpty) return null;
    try {
      return parseWorshipDateTime(v);
    } on FormatException {
      return null;
    }
  }

  static WorshipConflict conflict(Map<String, dynamic> json) => WorshipConflict(
    type: json['type'] == 'busy'
        ? WorshipConflictType.busy
        : WorshipConflictType.unavailable,
    startsAt: _date(json['starts_at']),
    endsAt: _date(json['ends_at']),
    detail: json['detail'] as String?,
  );

  static WorshipAvailability availability(Map<String, dynamic> json) =>
      WorshipAvailability(
        memberId: organizeInt(json['member_id']),
        status: switch (json['status']) {
          'unavailable' => WorshipAvailabilityStatus.unavailable,
          'busy' => WorshipAvailabilityStatus.busy,
          _ => WorshipAvailabilityStatus.available,
        },
        detail: json['detail'] as String?,
        startsAt: _date(json['starts_at']),
        endsAt: _date(json['ends_at']),
      );
}
