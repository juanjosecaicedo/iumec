import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// Monochrome pill showing a service's target audience (hidden for "general"
/// unless [showGeneral] is true).
class ServiceAudienceChip extends StatelessWidget {
  final String audience;
  final bool highlighted;
  final bool showGeneral;

  const ServiceAudienceChip({
    super.key,
    required this.audience,
    this.highlighted = false,
    this.showGeneral = false,
  });

  static String labelFor(BuildContext context, String audience) {
    final key = switch (audience) {
      'youth' => 'Jóvenes',
      'kids' => 'Niños',
      'men' => 'Caballeros',
      'women' => 'Damas',
      'couples' => 'Parejas',
      'seniors' => 'Adultos mayores',
      _ => 'General',
    };
    return context.tr(key);
  }

  @override
  Widget build(BuildContext context) {
    if (!showGeneral && audience == 'general') {
      return const SizedBox.shrink();
    }

    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: highlighted ? cs.surface : cs.surfaceContainer,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.groups_outlined,
            size: 12,
            color: highlighted ? cs.primary : cs.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            labelFor(context, audience),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: highlighted ? cs.primary : cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
