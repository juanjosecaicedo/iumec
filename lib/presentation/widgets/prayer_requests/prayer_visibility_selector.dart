import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

class PrayerVisibilitySelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const PrayerVisibilitySelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final options = [
      ('public', context.tr('Pública'),
          context.tr('Visible en el muro con tu nombre'), Icons.public_outlined),
      ('anonymous', context.tr('Anónima'),
          context.tr('Visible en el muro sin mostrar tu nombre'), Icons.visibility_off_outlined),
      ('pastoral_only', context.tr('Solo Equipo Pastoral'),
          context.tr('Privada, solo para pastores y líderes'), Icons.lock_outline),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('Visibilidad'),
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        for (final opt in options)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              onTap: () => onChanged(opt.$1),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: value == opt.$1
                        ? LuminaFaithDesignSystem.primary
                        : cs.outlineVariant,
                    width: value == opt.$1 ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      opt.$4,
                      size: 18,
                      color: value == opt.$1
                          ? LuminaFaithDesignSystem.primary
                          : cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(opt.$2,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 13)),
                          Text(opt.$3,
                              style: TextStyle(
                                  fontSize: 11.5, color: cs.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
