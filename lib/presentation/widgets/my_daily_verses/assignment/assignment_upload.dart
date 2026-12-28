import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/daily_verse_dates.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_verse_my_assignment.dart';
import 'assignment_date_tile.dart';
import 'assignment_time_left.dart';

/// B · Accepted: the verse still has to be uploaded. One row, so the home
/// stays in sight; the form tells the exact deadline.
class AssignmentUpload extends StatelessWidget {
  final DailyVerseMyAssignment assignment;
  final VoidCallback onUpload;

  const AssignmentUpload({super.key, required this.assignment, required this.onUpload});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final weekday = DailyVerseDates.weekday(assignment.assignedDate, english: AppStrings.of(context).isEnglish);
    final deadline = assignment.uploadDeadlineAt;
    return Semantics(
      container: true,
      label: context.tr('Tu asignación'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.inverseSurface,
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        ),
        child: Row(
          children: [
            AssignmentDateTile(assignedDate: assignment.assignedDate),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('Comparte el versículo del {day}').replaceAll('{day}', weekday),
                    style: LuminaFaithDesignSystem.interText(
                      15,
                      weight: FontWeight.w600,
                      height: 1.3,
                      color: cs.onInverseSurface,
                    ),
                  ),
                  if (deadline != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        assignmentTimeLeft(context, deadline),
                        style: LuminaFaithDesignSystem.interText(
                          13,
                          height: 1.4,
                          color: cs.onInverseSurface.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // On the inverse surface the default tonal button would vanish.
            FilledButton(
              onPressed: onUpload,
              style: FilledButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                shape: const StadiumBorder(),
                backgroundColor: cs.surface,
                foregroundColor: cs.onSurface,
                textStyle: LuminaFaithDesignSystem.interText(14, weight: FontWeight.w600),
              ),
              child: Text(context.tr('Subir')),
            ),
          ],
        ),
      ),
    );
  }
}
