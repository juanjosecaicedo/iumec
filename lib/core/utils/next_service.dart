import '../../domain/entities/church.dart';
import '../../domain/entities/church_service.dart';

typedef NextService = ({Church church, ChurchService service, DateTime startsAt});

/// The next service of the member's church, or of any church for a visitor.
/// Skips the ones called off and follows the ones moved to another time.
NextService? nextServiceOf(List<Church> churches, {int? churchId, DateTime? now}) {
  final own = churches.where((c) => c.id == '$churchId');
  return _soonest(own, now ?? DateTime.now()) ?? _soonest(churches, now ?? DateTime.now());
}

NextService? _soonest(Iterable<Church> churches, DateTime now) {
  NextService? best;
  for (final church in churches) {
    for (final service in church.services) {
      final startsAt = _nextStart(service, now);
      if (startsAt == null || (best != null && !startsAt.isBefore(best.startsAt))) continue;
      best = (church: church, service: service, startsAt: startsAt);
    }
  }
  return best;
}

DateTime? _nextStart(ChurchService service, DateTime now) {
  for (var week = 0; week < 5; week++) {
    final day = DateTime(now.year, now.month, now.day + (service.day - now.weekday) % 7 + week * 7);
    final change = service.upcomingExceptions.where((e) {
      final date = e.parsedDate;
      return date != null && date.year == day.year && date.month == day.month && date.day == day.day;
    }).firstOrNull;
    if (change != null && (change.isCancelled || change.isReplacedByEvent)) continue;
    final time = (change?.overrideStartTime ?? service.startTime).split(':').map(int.tryParse).toList();
    if (time.length < 2 || time[0] == null || time[1] == null) return null;
    final startsAt = DateTime(day.year, day.month, day.day, time[0]!, time[1]!);
    if (startsAt.isAfter(now)) return startsAt;
  }
  return null;
}
