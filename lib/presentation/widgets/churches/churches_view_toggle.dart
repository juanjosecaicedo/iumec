import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/church_directory_entry.dart';
import '../../providers/churches_directory_provider.dart';

/// Switches the churches tab between the list and the map, with a note on how
/// the list is sorted.
class ChurchesViewToggle extends StatelessWidget {
  const ChurchesViewToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final directory = context.watch<ChurchesDirectoryProvider>();
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        SegmentedButton<ChurchesView>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: ChurchesView.list,
              icon: const Icon(Icons.view_list_outlined, size: 18),
              label: Text(context.tr('Lista')),
            ),
            ButtonSegment(
              value: ChurchesView.map,
              icon: const Icon(Icons.map_outlined, size: 18),
              label: Text(context.tr('Mapa')),
            ),
          ],
          selected: {directory.view},
          onSelectionChanged: (s) => directory.setView(s.first),
        ),
        const SizedBox(width: 12),
        if (directory.userPoint != null)
          Expanded(
            child: Text(
              context.tr('Ordenado por cercanía'),
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}
