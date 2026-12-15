import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church.dart';
import 'church_map_markers.dart';
import 'church_map_tiles.dart';

/// A small, still map with the church's pin. Tapping it opens the route in
/// the device's maps app. Show it only for churches with a point.
class ChurchDetailMapPreview extends StatelessWidget {
  final Church church;
  final double height;
  final bool rounded;

  const ChurchDetailMapPreview({
    super.key,
    required this.church,
    required this.height,
    this.rounded = false,
  });

  @override
  Widget build(BuildContext context) {
    final point = church.point!;
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(rounded ? LuminaFaithDesignSystem.radiusLg : 0);

    return Semantics(
      button: true,
      label: context.tr('Cómo llegar'),
      child: ClipRRect(
        borderRadius: radius,
        child: SizedBox(
          height: height,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: toLatLng(point),
                initialZoom: 15,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                onTap: (_, _) => openChurchDirections(church),
              ),
              children: [
                ChurchMapTiles.tiles(),
                MarkerLayer(markers: [
                  Marker(
                    point: toLatLng(point),
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        shape: BoxShape.circle,
                        border: Border.all(color: cs.primary, width: 3),
                      ),
                      child: Icon(Icons.place, size: 20, color: cs.primary),
                    ),
                  ),
                ]),
                ChurchMapTiles.attribution(context),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
