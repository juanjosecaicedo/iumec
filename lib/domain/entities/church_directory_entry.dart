import 'church.dart';
import 'geo_point.dart';
import 'next_church_service.dart';

/// Which churches the directory shows.
enum ChurchesFilter { all, nearby, today }

/// How the directory shows them on phones and tablets in portrait.
enum ChurchesView { list, map }

/// A church as the directory shows it: with its distance from the member, when
/// their location is known, and its next service.
class ChurchDirectoryEntry {
  final Church church;
  final double? distanceKm;
  final NextChurchService? next;

  const ChurchDirectoryEntry({
    required this.church,
    this.distanceKm,
    this.next,
  });

  GeoPoint? get point => church.point;

  /// Builds, filters and sorts the entries: nearest first when [from] is
  /// known (churches without coordinates last), otherwise in API order.
  static List<ChurchDirectoryEntry> build({
    required List<Church> churches,
    required ChurchesFilter filter,
    required DateTime now,
    GeoPoint? from,
  }) {
    final entries = churches.map((c) {
      final p = c.point;
      return ChurchDirectoryEntry(
        church: c,
        distanceKm: from != null && p != null ? from.distanceKmTo(p) : null,
        next: NextChurchService.find(c.services, now),
      );
    }).where((e) => filter != ChurchesFilter.today || (e.next?.isToday ?? false));

    final list = entries.toList();
    if (from != null) {
      list.sort((a, b) {
        final da = a.distanceKm, db = b.distanceKm;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      });
    }
    return list;
  }
}
