import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/daily_verse_dates.dart';
import '../../../../domain/entities/daily_verse_my_assignment.dart';
import 'assignment_dark_card.dart';
import 'assignment_date_tile.dart';
import 'assignment_deadline_box.dart';

/// B · Accepted: the verse still has to be uploaded.
class AssignmentUpload extends StatelessWidget {
  final DailyVerseMyAssignment assignment;
  final VoidCallback onUpload;

  const AssignmentUpload({super.key, required this.assignment, required this.onUpload});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final weekday = DailyVerseDates.weekday(assignment.assignedDate, english: AppStrings.of(context).isEnglish);
    return AssignmentDarkCard(
      badge: context.tr('Aceptada'),
      children: [
        Row(
          children: [
            AssignmentDateTile(assignedDate: assignment.assignedDate),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('Comparte el versículo del {day}').replaceAll('{day}', weekday),
                    style: TextStyle(fontSize: 18, height: 1.3, fontWeight: FontWeight.w600, color: cs.onInverseSurface),
                  ),
                  if ((assignment.churchName ?? '').isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(assignment.churchName!, style: TextStyle(fontSize: 13, color: cs.onInverseSurface.withValues(alpha: 0.8))),
                    ),
                ],
              ),
            ),
          ],
        ),
        AssignmentDeadlineBox(label: 'Súbelo antes del', deadlineIso: assignment.uploadDeadlineAt),
        AssignmentLightButton(label: context.tr('Subir mi versículo'), icon: Icons.upload_rounded, onPressed: onUpload),
      ],
    );
  }
}
