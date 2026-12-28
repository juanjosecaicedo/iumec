import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/daily_verse_dates.dart';
import 'assignment_time_left.dart';

/// "Súbelo antes del …" with the time left, on the dark card.
class AssignmentDeadlineBox extends StatelessWidget {
  final String label;
  final String? deadlineIso;

  const AssignmentDeadlineBox({super.key, required this.label, required this.deadlineIso});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final english = AppStrings.of(context).isEnglish;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.onInverseSurface.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.timer_outlined, size: 20, color: cs.onInverseSurface),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(TextSpan(children: [
                  TextSpan(text: '${context.tr(label)} '),
                  TextSpan(
                    text: DailyVerseDates.deadline(deadlineIso, english: english),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ]), style: TextStyle(fontSize: 13, height: 1.4, color: cs.onInverseSurface)),
                Text(assignmentTimeLeft(context, deadlineIso), style: TextStyle(fontSize: 13, color: cs.onInverseSurface.withValues(alpha: 0.8))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
