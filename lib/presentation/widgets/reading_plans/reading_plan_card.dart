import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/reading_plan.dart';

class ReadingPlanCard extends StatelessWidget {
  final ReadingPlan plan;
  final VoidCallback onTap;

  const ReadingPlanCard({super.key, required this.plan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      plan.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (plan.isEnrolled)
                    Text(
                      '${plan.progressPercentage}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: LuminaFaithDesignSystem.primary,
                      ),
                    ),
                ],
              ),
              if (plan.description?.isNotEmpty ?? false) ...[
                const SizedBox(height: 4),
                Text(
                  plan.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 14, color: cs.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text('${plan.durationDays} ${context.tr('días')}',
                      style:
                          TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                  if (plan.isEnrolled && plan.streakDays > 0) ...[
                    const SizedBox(width: 12),
                    const Icon(Icons.local_fire_department_outlined,
                        size: 15, color: Color(0xFFD97706)),
                    const SizedBox(width: 2),
                    Text('${plan.streakDays}',
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD97706))),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
