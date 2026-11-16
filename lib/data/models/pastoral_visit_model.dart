import '../../domain/entities/pastoral_visit.dart';

int _toInt(dynamic v) {
  if (v == null) return 0;
  if (v is int) return v;
  if (v is num) return v.round();
  final s = v.toString();
  return int.tryParse(s) ?? double.tryParse(s)?.round() ?? 0;
}

String? _toStr(dynamic v) {
  if (v == null) return null;
  if (v is String) return v;
  if (v is num || v is bool) return v.toString();
  return null;
}

class PastoralVisitModel extends PastoralVisit {
  const PastoralVisitModel({
    required super.id,
    required super.churchId,
    required super.memberId,
    required super.visitType,
    required super.reason,
    required super.status,
    super.scheduledAt,
    super.completedAt,
    super.notes,
    super.outcome,
    super.assignedMemberName,
  });

  factory PastoralVisitModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    final assigned = attrs['assigned_member'] is Map<String, dynamic>
        ? attrs['assigned_member'] as Map<String, dynamic>
        : null;
    return PastoralVisitModel(
      id: _toInt(json['id'] ?? attrs['id']),
      churchId: _toInt(attrs['church_id']),
      memberId: _toInt(attrs['member_id']),
      visitType: _toStr(attrs['visit_type']) ?? 'home_visit',
      reason: _toStr(attrs['reason']) ?? 'requested',
      status: _toStr(attrs['status']) ?? 'pending',
      scheduledAt: _toStr(attrs['scheduled_at']),
      completedAt: _toStr(attrs['completed_at']),
      notes: _toStr(attrs['notes']),
      outcome: _toStr(attrs['outcome']),
      assignedMemberName: _toStr(assigned?['full_name']),
    );
  }
}
