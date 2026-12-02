enum WorshipConflictType { unavailable, busy }

/// Why the server refused to schedule someone (HTTP 409).
class WorshipConflict {
  final WorshipConflictType type;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? detail;

  const WorshipConflict({
    required this.type,
    this.startsAt,
    this.endsAt,
    this.detail,
  });
}

/// Thrown when scheduling someone clashes with their time (HTTP 409). Sending
/// the same request with `force` schedules them anyway.
class WorshipScheduleConflict implements Exception {
  final String message;
  final List<WorshipConflict> conflicts;

  const WorshipScheduleConflict(this.message, this.conflicts);
}
