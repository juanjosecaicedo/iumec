import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import 'hub_card.dart';

/// A small part of the hub: its picture, its name, a big value and a hint.
class HubTile extends StatelessWidget {
  final Color color;
  final Widget picture;
  final String label;
  final String value;
  final String hint;
  final VoidCallback onTap;

  const HubTile({super.key, required this.color, required this.picture, required this.label, required this.value, required this.hint, required this.onTap});

  @override
  Widget build(BuildContext context) => HubCard(
        color: color,
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(height: 66, child: Align(alignment: Alignment.centerLeft, widthFactor: 1, child: picture)),
          const SizedBox(height: 8),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: GamePalette.text(13, weight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 8),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: GamePalette.title(20, height: 1.2, color: Colors.white)),
          const SizedBox(height: 8),
          Text(hint, maxLines: 2, overflow: TextOverflow.ellipsis, style: GamePalette.text(13, color: Colors.white)),
        ]),
      );
}
