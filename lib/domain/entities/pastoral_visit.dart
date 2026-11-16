class PastoralVisit {
  final int id;
  final int churchId;
  final int memberId;
  final String visitType;
  final String reason;
  final String status;
  final String? scheduledAt;
  final String? completedAt;
  final String? notes;
  final String? outcome;
  final String? assignedMemberName;

  const PastoralVisit({
    required this.id,
    required this.churchId,
    required this.memberId,
    required this.visitType,
    required this.reason,
    required this.status,
    this.scheduledAt,
    this.completedAt,
    this.notes,
    this.outcome,
    this.assignedMemberName,
  });
}

class CreatePastoralVisitParams {
  final int memberId;
  final String visitType;
  final String reason;
  final String? scheduledAt;
  final String? notes;

  const CreatePastoralVisitParams({
    required this.memberId,
    required this.visitType,
    this.reason = 'requested',
    this.scheduledAt,
    this.notes,
  });
}
