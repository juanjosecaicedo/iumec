import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/daily_verse_dates.dart';
import '../../../../domain/entities/daily_verse_my_assignment.dart';

/// C · An administrator asked for changes: the reason and a way back in.
class AssignmentChanges extends StatelessWidget {
  final DailyVerseMyAssignment assignment;
  final VoidCallback onFix;

  const AssignmentChanges({super.key, required this.assignment, required this.onFix});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final deadline = DailyVerseDates.deadline(assignment.uploadDeadlineAt, english: AppStrings.of(context).isEnglish);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.error.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Icon(Icons.warning_amber_rounded, size: 20, color: cs.error),
            const SizedBox(width: 10),
            Expanded(child: Text(context.tr('Ajusta tu versículo'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
          ]),
          if ((assignment.changesRequestedReason ?? '').isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: cs.errorContainer, borderRadius: BorderRadius.circular(10)),
              child: Text(
                '“${assignment.changesRequestedReason}”',
                style: TextStyle(fontSize: 13, height: 1.45, color: cs.onErrorContainer),
              ),
            ),
          ],
          if (deadline.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              context.tr('Reenvíalo antes del {deadline}.').replaceAll('{deadline}', deadline),
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              backgroundColor: cs.inverseSurface,
              foregroundColor: cs.onInverseSurface,
            ),
            onPressed: onFix,
            child: Text(context.tr('Corregir y reenviar')),
          ),
        ],
      ),
    );
  }
}
