/// Builds a Google Calendar "add event" link, which opens on phones,
/// tablets and computers without any extra package.
String googleCalendarLink({
  required String title,
  required DateTime start,
  Duration duration = const Duration(hours: 1),
  String? details,
  String? location,
}) {
  String stamp(DateTime d) {
    final u = d.toUtc();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${u.year}${two(u.month)}${two(u.day)}T${two(u.hour)}${two(u.minute)}00Z';
  }

  final params = <String, String>{
    'action': 'TEMPLATE',
    'text': title,
    'dates': '${stamp(start)}/${stamp(start.add(duration))}',
    if (details != null && details.trim().isNotEmpty) 'details': details.trim(),
    if (location != null && location.trim().isNotEmpty) 'location': location.trim(),
  };
  return Uri.https('calendar.google.com', '/calendar/render', params).toString();
}
