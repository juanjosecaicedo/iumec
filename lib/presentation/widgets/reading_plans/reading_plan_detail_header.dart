import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/reading_plan.dart';

class ReadingPlanDetailHeader extends StatelessWidget {
  final ReadingPlan plan;
  final bool submitting;
  final VoidCallback onStart;

  const ReadingPlanDetailHeader({
    super.key,
    required this.plan,
    required this.submitting,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(plan.title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            if (plan.description?.isNotEmpty ?? false) ...[
              const SizedBox(height: 6),
              Text(plan.description!,
                  style: TextStyle(fontSize: 13.5, color: cs.onSurfaceVariant)),
            ],
            const SizedBox(height: 12),
            if (plan.isEnrolled) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${context.tr('Racha')}: ${plan.streakDays} ${context.tr('días')}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, color: Color(0xFFD97706))),
                  Text('${plan.progressPercentage}%',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: LuminaFaithDesignSystem.primary)),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (plan.progressPercentage.clamp(0, 100)) / 100,
                  minHeight: 8,
                  color: LuminaFaithDesignSystem.primary,
                ),
              ),
            ] else
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: LuminaFaithDesignSystem.primary),
                  onPressed: submitting ? null : onStart,
                  child: Text(context.tr('Iniciar Plan')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
