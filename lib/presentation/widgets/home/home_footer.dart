import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

import '../../../core/l10n/app_strings.dart';
class HomeFooter extends StatelessWidget {
  const HomeFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final onSurfaceVariant = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ClipOval(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: Image(
                    image: AssetImage('assets/logo.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                context.tr('Iglesia Unión Misionera Evangélica Colombia'),
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: onSurfaceVariant.withValues(alpha: 0.9),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            context.tr('Palabra • Fe • Acción'),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: onSurfaceVariant.withValues(alpha: 0.65),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
