import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/church_directory_entry.dart';
import '../../../domain/entities/geo_point.dart';

LatLng toLatLng(GeoPoint p) => LatLng(p.latitude, p.longitude);

/// The map pins: an ink dot per church, the selected one as a green pill
/// with its name, and the member's own position as a ringed dot.
List<Marker> churchMapMarkers({
  required BuildContext context,
  required List<ChurchDirectoryEntry> entries,
  required String? selectedId,
  required ValueChanged<String> onTap,
  GeoPoint? userPoint,
}) {
  final cs = Theme.of(context).colorScheme;
  final markers = <Marker>[];

  if (userPoint != null) {
    markers.add(Marker(
      point: toLatLng(userPoint),
      width: 22,
      height: 22,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cs.onSurface,
          shape: BoxShape.circle,
          border: Border.all(color: cs.surface, width: 4),
        ),
      ),
    ));
  }

  for (final e in entries) {
    final p = e.point;
    if (p == null) continue;
    final selected = e.church.id == selectedId;
    markers.add(Marker(
      point: toLatLng(p),
      width: selected ? 180 : 44,
      height: 44,
      child: Center(
        child: Tooltip(
          message: e.church.name,
          child: GestureDetector(
            onTap: () => onTap(e.church.id),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Container(
                height: selected ? 36 : 28,
                constraints: BoxConstraints(minWidth: selected ? 36 : 28),
                padding: EdgeInsets.symmetric(horizontal: selected ? 12 : 0),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? cs.primaryContainer : cs.onSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: selected ? cs.primary : cs.surface, width: 3),
                ),
                child: selected
                    ? Text(
                        e.church.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.primary),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    ));
  }
  return markers;
}
