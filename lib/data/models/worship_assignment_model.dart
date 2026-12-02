import '../../core/utils/worship_date_format.dart';
import '../../domain/entities/worship_assignment.dart';

class WorshipAssignmentModel extends WorshipAssignment {
  const WorshipAssignmentModel({
    required super.id,
    required super.planId,
    required super.planTitle,
    required super.planStartsAt,
    required super.positionName,
    required super.leadsWorship,
    required super.status,
    super.declineReason,
    super.publishedBy,
    super.songsCount,
  });

  /// Reads one JSON:API resource (`{id, type, attributes}`).
  factory WorshipAssignmentModel.fromJson(Map<String, dynamic> json) {
    final a = (json['attributes'] as Map?)?.cast<String, dynamic>() ?? json;
    final plan = (a['plan'] as Map?)?.cast<String, dynamic>() ?? const {};
    return WorshipAssignmentModel(
      id: int.parse('${json['id']}'),
      planId: int.parse('${a['worship_plan_id'] ?? plan['id']}'),
      planTitle: '${plan['title'] ?? ''}',
      planStartsAt: parseWorshipDateTime('${plan['starts_at']}'),
      positionName: '${a['position_name'] ?? ''}',
      leadsWorship: a['leads_worship'] == true || a['leads_worship'] == 1,
      status: WorshipAssignmentStatus.values.firstWhere(
        (s) => s.name == a['status'],
        orElse: () => WorshipAssignmentStatus.pending,
      ),
      declineReason: a['decline_reason'] as String?,
      publishedBy: plan['published_by'] as String?,
      songsCount: int.tryParse('${plan['songs_count'] ?? 0}') ?? 0,
    );
  }
}
