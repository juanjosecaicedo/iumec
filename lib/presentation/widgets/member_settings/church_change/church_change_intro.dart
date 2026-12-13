import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// What changing church means, above the list of churches.
class ChurchChangeIntro extends StatelessWidget {
  const ChurchChangeIntro({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      context.tr(
        'Elige la sede a la que asistes ahora. Tu historial de asistencia, cursos y retos se conserva.',
      ),
      style: Theme.of(context)
          .textTheme
          .bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }
}
