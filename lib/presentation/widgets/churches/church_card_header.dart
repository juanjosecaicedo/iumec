import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/church_directory_entry.dart';
import 'church_card_logo.dart';
import 'church_labels.dart';

/// Logo, name, address and distance of a church card.
class ChurchCardHeader extends StatelessWidget {
  final ChurchDirectoryEntry entry;
  const ChurchCardHeader({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final church = entry.church;
    final km = entry.distanceKm;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ChurchCardLogo(church: church),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                church.name,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                ChurchLabels.address(context, church),
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (km != null) ...[
          const SizedBox(width: 8),
          Text(
            ChurchLabels.distance(context, km),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ],
    );
  }
}
