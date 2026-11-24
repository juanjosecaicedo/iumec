import 'package:material_ui/material_ui.dart';

import 'registration_step_meta.dart';

/// Kicker, question-style title and helper subtitle for a step.
class RegistrationStepIntro extends StatelessWidget {
  final RegistrationStepMeta meta;

  const RegistrationStepIntro({super.key, required this.meta});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          meta.kicker,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            meta.title,
            style: tt.headlineMedium!.copyWith(
              fontSize: 28,
              height: 34 / 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: cs.onSurface,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          meta.subtitle,
          style: tt.bodyLarge!.copyWith(
            fontSize: 15,
            height: 22 / 15,
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
