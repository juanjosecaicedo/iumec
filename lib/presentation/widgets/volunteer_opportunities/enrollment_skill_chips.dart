import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

class EnrollmentSkillChips extends StatelessWidget {
  final List<String> skills;
  const EnrollmentSkillChips({super.key, required this.skills});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: skills
          .map(
            (s) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(
                  LuminaFaithDesignSystem.radiusFull,
                ),
              ),
              child: Text(
                s,
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
