import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/church_selector_provider.dart';
import '../../providers/churches_directory_provider.dart';
import 'church_map_markers.dart';
import 'church_map_selected_card.dart';
import 'church_map_tiles.dart';

/// Every church with coordinates on an OpenStreetMap map. Tapping a pin
/// shows the church at the bottom; the button centres on the member.
class ChurchesMapPane extends StatefulWidget {
  const ChurchesMapPane({super.key});

  @override
  State<ChurchesMapPane> createState() => _ChurchesMapPaneState();
}

class _ChurchesMapPaneState extends State<ChurchesMapPane> {
  // Cali, where the national office is: the view when no church has a point.
  static final _fallbackCenter = LatLng(3.4516, -76.5320);
  final _controller = MapController();

  Future<void> _centerOnMe(ChurchesDirectoryProvider directory) async {
    await directory.locate();
    final p = directory.userPoint;
    if (p != null && mounted) _controller.move(toLatLng(p), 13);
  }

  @override
  Widget build(BuildContext context) {
    final churches = context.watch<ChurchSelectorProvider>().churches;
    final directory = context.watch<ChurchesDirectoryProvider>();
    final entries = directory.entriesFor(churches);
    final points = [for (final e in entries) if (e.point != null) toLatLng(e.point!)];
    final selected = entries.where((e) => e.church.id == directory.selectedId).firstOrNull;

    return Stack(children: [
      FlutterMap(
        key: ValueKey(points.length),
        mapController: _controller,
        options: MapOptions(
          initialCenter: points.isEmpty ? _fallbackCenter : points.first,
          initialZoom: 9,
          initialCameraFit: points.length > 1
              ? CameraFit.coordinates(coordinates: points, padding: const EdgeInsets.all(64), maxZoom: 14)
              : null,
          onTap: (_, _) => directory.select(null),
          interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
        ),
        children: [
          ChurchMapTiles.tiles(),
          MarkerLayer(
            markers: churchMapMarkers(
              context: context,
              entries: entries,
              selectedId: directory.selectedId,
              onTap: directory.select,
              userPoint: directory.userPoint,
            ),
          ),
          ChurchMapTiles.attribution(context),
        ],
      ),
      if (points.isEmpty && churches.isNotEmpty)
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(context.tr('Estas sedes aún no tienen ubicación en el mapa.')),
            ),
          ),
        ),
      Positioned(
        right: 16,
        bottom: selected != null ? 196 : 40,
        child: FloatingActionButton.small(
          heroTag: null,
          tooltip: context.tr('Mi ubicación'),
          onPressed: directory.locating ? null : () => _centerOnMe(directory),
          child: directory.locating
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.my_location),
        ),
      ),
      if (selected != null)
        Positioned(left: 12, right: 12, bottom: 28, child: ChurchMapSelectedCard(entry: selected)),
    ]);
  }
}
