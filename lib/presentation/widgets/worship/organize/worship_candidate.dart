import '../../../../domain/entities/worship_availability.dart';
import '../../../../domain/entities/worship_conflict.dart';

/// A member of a worship group who can be chosen.
class WorshipCandidate {
  final int memberId;
  final String name;
  final int? teamId;
  final String groupName;
  final WorshipAvailability? availability;

  const WorshipCandidate({
    required this.memberId,
    required this.name,
    this.teamId,
    required this.groupName,
    this.availability,
  });

  WorshipAvailabilityStatus get status =>
      availability?.status ?? WorshipAvailabilityStatus.available;

  bool get isAvailable => status == WorshipAvailabilityStatus.available;

  /// Available first, then busy, then unavailable.
  int get rank => switch (status) {
    WorshipAvailabilityStatus.available => 0,
    WorshipAvailabilityStatus.busy => 1,
    WorshipAvailabilityStatus.unavailable => 2,
  };

  /// The notice to show before scheduling someone who is not available.
  WorshipConflict? get conflict {
    final a = availability;
    if (a == null || isAvailable) return null;
    return WorshipConflict(
      type: a.status == WorshipAvailabilityStatus.busy
          ? WorshipConflictType.busy
          : WorshipConflictType.unavailable,
      startsAt: a.startsAt,
      endsAt: a.endsAt,
      detail: a.detail,
    );
  }
}
