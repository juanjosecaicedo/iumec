class ChurchService {
  final String id;
  final String name;
  final String startTime;
  final String endTime;
  final int day;
  final String? description;
  final int? expectedAttendees;

  const ChurchService({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.day,
    this.description,
    this.expectedAttendees,
  });

  String get dayName {
    const days = {
      1: 'Domingo',
      2: 'Lunes',
      3: 'Martes',
      4: 'Miércoles',
      5: 'Jueves',
      6: 'Viernes',
      7: 'Sábado',
    };
    return days[day] ?? 'Día $day';
  }

  String get timeRange {
    String trim(String t) => t.length > 5 ? t.substring(0, 5) : t;
    return '${trim(startTime)} – ${trim(endTime)}';
  }
}
