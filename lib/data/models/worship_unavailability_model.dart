import '../../core/utils/worship_date_format.dart';
import '../../domain/entities/worship_unavailability.dart';

class WorshipUnavailabilityModel extends WorshipUnavailability {
  const WorshipUnavailabilityModel({
    required super.id,
    required super.startsAt,
    required super.endsAt,
    super.reason,
  });

  /// Reads one JSON:API resource (`{id, type, attributes}`).
  factory WorshipUnavailabilityModel.fromJson(Map<String, dynamic> json) {
    final a = (json['attributes'] as Map?)?.cast<String, dynamic>() ?? json;
    return WorshipUnavailabilityModel(
      id: int.parse('${json['id']}'),
      startsAt: parseWorshipDateTime('${a['starts_at']}'),
      endsAt: parseWorshipDateTime('${a['ends_at']}'),
      reason: a['reason'] as String?,
    );
  }
}
