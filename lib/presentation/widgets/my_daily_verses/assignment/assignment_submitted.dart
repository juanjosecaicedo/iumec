import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/daily_verse_dates.dart';
import '../../../../domain/entities/daily_verse_my_assignment.dart';

/// D · Sent: in review (or already approved), editable if the settings allow.
class AssignmentSubmitted extends StatelessWidget {
  final DailyVerseMyAssignment assignment;
  final DailyVerseConfig config;
  final VoidCallback onEdit;

  const AssignmentSubmitted({super.key, required this.assignment, required this.config, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final verse = assignment.existingVerse;
    final reference = verse == null ? context.tr('Tu versículo') : verse.formattedReference;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(child: Text(reference, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: cs.outline)),
              child: Text(context.tr('En revisión'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
            ),
          ]),
          const SizedBox(height: 10),
          Text(publishLine(context, assignment.assignedDate, config), style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant)),
          if (config.allowEditAfterSubmit) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
              onPressed: onEdit,
              child: Text(context.tr('Editar envío')),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Te avisaremos cuando sea aprobado. Se publica el … a las …".
String publishLine(BuildContext context, String assignedDate, DailyVerseConfig config) {
  final english = AppStrings.of(context).isEnglish;
  final day = DailyVerseDates.day(assignedDate, english: english);
  final time = DailyVerseDates.time(config.publishTime);
  final when = time.isEmpty
      ? context.tr('Se publica el {day}.').replaceAll('{day}', day)
      : context.tr('Se publica el {day} a las {time}.').replaceAll('{day}', day).replaceAll('{time}', time);
  final first = config.requireApproval
      ? context.tr('Te avisaremos cuando sea aprobado.')
      : context.tr('Quedó aprobado.');
  return '$first $when';
}
