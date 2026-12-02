import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/worship_date_format.dart';
import '../../../../domain/entities/worship_plan_source.dart';
import '../common/worship_date_block.dart';
import 'worship_sheet_frame.dart';

/// Lets the scheduler choose which pending service or event to plan.
Future<WorshipPlanSource?> showWorshipSourceSheet(
  BuildContext context,
  List<WorshipPlanSource> sources,
) => showModalBottomSheet<WorshipPlanSource>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => WorshipSheetFrame(
    title: 'Nueva programación',
    subtitle: 'Servicios y eventos sin programar.',
    child: sources.isEmpty
        ? Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(context.tr('No hay nada pendiente por programar.')),
            ),
          )
        : ListView(
            shrinkWrap: true,
            children: [for (final s in sources) _SourceTile(source: s)],
          ),
  ),
);

class _SourceTile extends StatelessWidget {
  final WorshipPlanSource source;
  const _SourceTile({required this.source});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return ListTile(
      minTileHeight: 64,
      contentPadding: EdgeInsets.zero,
      leading: WorshipDateBlock(source.startsAt),
      title: Text(
        source.title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(worshipDayAndTime(locale, source.startsAt)),
      onTap: () => Navigator.pop(context, source),
    );
  }
}
