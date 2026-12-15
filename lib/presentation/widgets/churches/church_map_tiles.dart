import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

/// The OpenStreetMap base layer and its required credit, shared by every map
/// in the churches screens.
class ChurchMapTiles {
  static const _attribution = '© OpenStreetMap';

  static Widget tiles() => TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.juan.iumec',
      );

  // ignore: deprecated_member_use
  static Widget attribution(BuildContext context) => SimpleAttributionWidget(
        backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0.85),
        source: const Text(_attribution),
      );
}
