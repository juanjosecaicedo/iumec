import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'assessment_labels.dart';

/// "Question 3 of 10", a progress bar and, when timed, the countdown.
class AssessmentProgressHeader extends StatelessWidget implements PreferredSizeWidget {
  final int number;
  final int total;
  final int answered;
  final int? remainingSeconds;

  const AssessmentProgressHeader({
    super.key,
    required this.number,
    required this.total,
    required this.answered,
    this.remainingSeconds,
  });

  @override
  Size get preferredSize => const Size.fromHeight(44);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final seconds = remainingSeconds;
    final urgent = seconds != null && seconds <= 60;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(AssessmentLabels.questionOf(context, number, total),
                    style: TextStyle(fontSize: 13.5, color: cs.onSurfaceVariant, fontWeight: FontWeight.w600)),
              ),
              if (seconds != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: urgent ? cs.errorContainer : cs.surfaceContainer,
                    borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer_outlined, size: 15, color: urgent ? cs.onErrorContainer : cs.onSurface),
                      const SizedBox(width: 4),
                      Text(AssessmentLabels.clock(seconds),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: urgent ? cs.onErrorContainer : cs.onSurface,
                          )),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : answered / total,
              minHeight: 6,
              backgroundColor: cs.surfaceContainer,
            ),
          ),
        ],
      ),
    );
  }
}
