import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church_directory_entry.dart';
import '../../screens/church/church_detail_screen.dart';
import 'church_card_header.dart';
import 'church_next_service_line.dart';

/// The church picked on the map, floating over its bottom edge.
class ChurchMapSelectedCard extends StatelessWidget {
  final ChurchDirectoryEntry entry;
  const ChurchMapSelectedCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Material(
          color: cs.surface,
          elevation: 6,
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusXl - 4),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ChurchCardHeader(entry: entry),
                const SizedBox(height: 10),
                ChurchNextServiceLine(entry: entry, showWeek: false),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => ChurchDetailScreen.open(context, entry),
                      child: Text(context.tr('Ver sede')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => openChurchDirections(entry.church),
                      icon: const Icon(Icons.near_me_outlined, size: 18),
                      label: Text(context.tr('Cómo llegar')),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
