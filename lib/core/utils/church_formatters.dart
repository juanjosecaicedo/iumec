import '../../domain/entities/church.dart';
import '../../domain/entities/church_service.dart';
import 'url_launcher_util.dart';

String churchAbbreviation(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  if (words.length >= 2) {
    final first = words[0][0];
    final second = words[1][0];
    final third = words.length >= 3
        ? words[2][0]
        : (words[1].length > 1 ? words[1][1] : '');
    return '$first$second$third'.toUpperCase();
  }
  return name.length >= 3
      ? name.substring(0, 3).toUpperCase()
      : name.toUpperCase();
}

String formatServiceTime(String raw) {
  final parts = raw.split(':');
  if (parts.length < 2) return raw;
  final hour = int.tryParse(parts[0]) ?? 0;
  final minute = int.tryParse(parts[1]) ?? 0;
  final period = hour >= 12 ? 'PM' : 'AM';
  final h = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
  final m = minute.toString().padLeft(2, '0');
  return '$h:$m $period';
}

List<String> groupChurchServices(List<ChurchService> services) {
  if (services.isEmpty) return [];
  final Map<int, List<ChurchService>> byDay = {};
  for (final s in services) {
    byDay.putIfAbsent(s.day, () => []).add(s);
  }
  final sortedDays = byDay.keys.toList()..sort();
  final List<String> chips = [];
  for (final day in sortedDays) {
    final list = byDay[day]!;
    final dayName = list.first.dayName;
    final times = list.map((s) => formatServiceTime(s.startTime)).join(' y ');
    final note = list.any((s) => s.name.toLowerCase().contains('oración'))
        ? ' (Oración)'
        : '';
    chips.add('$dayName: $times$note');
  }
  return chips;
}

void openChurchDirections(Church church) {
  String query;
  if (church.latitude != null &&
      church.longitude != null &&
      church.latitude!.trim().isNotEmpty &&
      church.longitude!.trim().isNotEmpty) {
    query = '${church.latitude},${church.longitude}';
  } else if (church.address != null && church.address!.trim().isNotEmpty) {
    query = '${church.address}, ${church.city ?? ''}, Colombia';
  } else {
    query = '${church.name}, ${church.city ?? 'Colombia'}';
  }
  final url =
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}';
  openExternalUrl(url);
}
