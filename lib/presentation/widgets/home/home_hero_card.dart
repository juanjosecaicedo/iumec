import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/home_formatters.dart';
import '../../../design_system.dart';
import '../../providers/churches_provider.dart';
import 'home_hero_footer.dart';

import '../../../core/l10n/app_strings.dart';
class HomeHeroCard extends StatelessWidget {
  final VoidCallback onViewSchedules;
  const HomeHeroCard({super.key, required this.onViewSchedules});

  @override
  Widget build(BuildContext context) {
    final churches = context.watch<ChurchesProvider>().churches;
    final nextServiceLabel = getNextServiceLabel(churches);
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
            border: Border.all(color: cs.outlineVariant),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    context.tr('IUMEC • CASA DE ORACIÓN'),
                    style: Theme.of(context).textTheme.labelMedium!.copyWith(
                      color: cs.onSurfaceVariant,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                  Text(
                    context.tr('+Palabra +Fe +Acción'),
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                context.tr('Bienvenidos a Casa'),
                style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                  color: cs.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.tr('Encuentra tu lugar de crecimiento espiritual, comunión fraternal y servicio en nuestras sedes.'),
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.78),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              HomeHeroFooter(
                nextServiceLabel: nextServiceLabel,
                onViewSchedules: onViewSchedules,
              ),
            ],
          ),
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
      ],
    );
  }
}
