enum WorshipAvailabilityStatus { available, unavailable, busy }

/// Whether a person of the worship groups can serve in one plan.
class WorshipAvailability {
  final int memberId;
  final WorshipAvailabilityStatus status;

  /// Reason when unavailable, title of the other service when busy.
  final String? detail;
  final DateTime? startsAt;
  final DateTime? endsAt;

  const WorshipAvailability({
    required this.memberId,
    this.status = WorshipAvailabilityStatus.available,
    this.detail,
    this.startsAt,
    this.endsAt,
  });
}
