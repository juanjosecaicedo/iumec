import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/church_directory_entry.dart';
import 'church_labels.dart';

/// One line about when the church meets: the next service (green dot when it
/// is today), or a note that the times are confirmed at the church.
class ChurchNextServiceLine extends StatelessWidget {
  final ChurchDirectoryEntry entry;
  final bool showWeek;

  const ChurchNextServiceLine({
    super.key,
    required this.entry,
    this.showWeek = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final next = entry.next;
    final style = TextStyle(fontSize: 13, color: cs.onSurfaceVariant);

    if (next == null) {
      return Row(children: [
        Icon(Icons.schedule, size: 16, color: cs.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(child: Text(context.tr('Horarios por confirmar con la sede'), style: style)),
      ]);
    }

    final week = ChurchLabels.week(context, entry.church.services);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: next.isToday ? cs.primary : cs.onSurfaceVariant,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(style: style, children: [
              TextSpan(text: '${context.tr('Próximo culto')}: '),
              TextSpan(
                text: ChurchLabels.next(context, next),
                style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurface),
              ),
              if (showWeek) TextSpan(text: '\n$week'),
            ]),
          ),
        ),
      ],
    );
  }
}
