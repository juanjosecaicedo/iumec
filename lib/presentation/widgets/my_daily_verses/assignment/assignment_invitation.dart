import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/daily_verse_dates.dart';
import '../../../../domain/entities/daily_verse_my_assignment.dart';
import '../../../providers/daily_verse_assignment_provider.dart';
import 'assignment_dark_card.dart';
import 'assignment_decline_sheet.dart';

/// A · The member was chosen: accept, or say they can't.
class AssignmentInvitation extends StatelessWidget {
  final DailyVerseMyAssignment assignment;

  const AssignmentInvitation({super.key, required this.assignment});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = context.watch<DailyVerseAssignmentProvider>();
    final english = AppStrings.of(context).isEnglish;
    final busy = provider.responding;
    final title = context.tr('Fuiste elegido para compartir el versículo del {day}')
        .replaceAll('{day}', DailyVerseDates.day(assignment.assignedDate, english: english));
    final deadline = DailyVerseDates.deadline(assignment.responseDeadlineAt, english: english);
    return AssignmentDarkCard(
      children: [
        Text(title, style: TextStyle(fontSize: 17, height: 1.35, fontWeight: FontWeight.w600, color: cs.onInverseSurface)),
        if (deadline.isNotEmpty)
          Text(
            context.tr('Responde antes del {deadline}.').replaceAll('{deadline}', deadline),
            style: TextStyle(fontSize: 13, height: 1.4, color: cs.onInverseSurface.withValues(alpha: 0.8)),
          ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: cs.onInverseSurface,
                  side: BorderSide(color: cs.onInverseSurface.withValues(alpha: 0.4)),
                ),
                onPressed: busy ? null : () => showAssignmentDeclineSheet(context),
                child: Text(context.tr('No puedo')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AssignmentLightButton(
                label: context.tr('Aceptar'),
                onPressed: busy ? null : () => provider.respond('accept'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
