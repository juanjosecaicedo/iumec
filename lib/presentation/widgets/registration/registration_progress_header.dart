import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';

/// Onboarding top bar: back, "Paso X de Y", close and a segmented progress
/// bar where completed/current segments use the brand green.
class RegistrationProgressHeader extends StatelessWidget {
  final int step;
  final int total;
  final VoidCallback onBack;
  final VoidCallback onClose;

  const RegistrationProgressHeader({
    super.key,
    required this.step,
    required this.total,
    required this.onBack,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = '${context.tr('Paso')} ${step + 1} ${context.tr('de')} $total';

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: context.tr('Atrás'),
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant,
                ),
              ),
              IconButton(
                tooltip: context.tr('Salir del registro'),
                onPressed: onClose,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
              child: Row(
                children: [
                  for (var i = 0; i < total; i++) ...[
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 4,
                        decoration: BoxDecoration(
                          color: i <= step ? cs.primary : cs.outlineVariant,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    if (i < total - 1) const SizedBox(width: 4),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
