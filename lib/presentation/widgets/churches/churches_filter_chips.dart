import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church_directory_entry.dart';
import '../../providers/churches_directory_provider.dart';

/// Quick filters: all churches, nearest first (asks for the location), or
/// only those with a service today.
class ChurchesFilterChips extends StatelessWidget {
  const ChurchesFilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    final directory = context.watch<ChurchesDirectoryProvider>();
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final cs = Theme.of(context).colorScheme;
    final labels = {
      ChurchesFilter.all: context.tr('Todas'),
      ChurchesFilter.nearby: context.tr('Cerca de mí'),
      ChurchesFilter.today: context.tr('Culto hoy'),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: margin),
          child: Row(
            children: [
              for (final f in ChurchesFilter.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(labels[f]!),
                    avatar: f == ChurchesFilter.nearby && directory.locating
                        ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                        : null,
                    selected: directory.filter == f,
                    onSelected: (_) => directory.setFilter(f),
                  ),
                ),
            ],
          ),
        ),
        if (directory.locationDenied && directory.filter == ChurchesFilter.nearby)
          Padding(
            padding: EdgeInsets.fromLTRB(margin, 8, margin, 0),
            child: Text(
              context.tr('Activa la ubicación para ver las sedes más cercanas.'),
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}
