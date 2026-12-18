import 'service_exception.dart';

class ChurchService {
  final String id;
  final String name;
  final String startTime;
  final String endTime;
  final int day;
  final String? description;
  final int? expectedAttendees;
  final String targetAudience;
  final List<ServiceException> upcomingExceptions;

  const ChurchService({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.day,
    this.description,
    this.expectedAttendees,
    this.targetAudience = 'general',
    this.upcomingExceptions = const [],
  });

  bool get isSegmentedAudience => targetAudience != 'general';

  bool get hasUpcomingException => upcomingExceptions.isNotEmpty;

  ServiceException? get nextException =>
      upcomingExceptions.isNotEmpty ? upcomingExceptions.first : null;

  String get dayName {
    const days = {
      1: 'Lunes',
      2: 'Martes',
      3: 'Miércoles',
      4: 'Jueves',
      5: 'Viernes',
      6: 'Sábado',
      7: 'Domingo',
    };
    return days[day] ?? 'Día $day';
  }

  String get timeRange {
    String trim(String t) => t.length > 5 ? t.substring(0, 5) : t;
    return '${trim(startTime)} – ${trim(endTime)}';
  }
}
