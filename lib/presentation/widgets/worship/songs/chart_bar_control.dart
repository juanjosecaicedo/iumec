import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// One cell of the bottom bar: small label over a bold value. [highlighted]
/// (a non-default notation) paints it in the active green.
class ChartBarControl extends StatelessWidget {
  final String label;
  final String value;
  final bool highlighted;
  final VoidCallback onTap;

  const ChartBarControl({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = highlighted ? cs.onPrimaryContainer : cs.onSurface;
    final title = context.tr(label);
    return Expanded(
      child: Semantics(
        button: true,
        label: '$title, $value',
        excludeSemantics: true,
        child: Container(
          margin: highlighted
              ? const EdgeInsets.symmetric(horizontal: 4, vertical: 6)
              : null,
          decoration: BoxDecoration(
            color: highlighted ? cs.primaryContainer : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 11,
                      color: highlighted ? fg : cs.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 17,
                      height: 22 / 17,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
