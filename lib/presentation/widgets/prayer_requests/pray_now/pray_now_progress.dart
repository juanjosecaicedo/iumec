import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Close button, "3 of 12" and one segment per request.
class PrayNowProgress extends StatelessWidget {
  final int index;
  final int total;

  const PrayNowProgress({super.key, required this.index, required this.total});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: context.tr('Cerrar'),
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.close),
            ),
            Expanded(
              child: Text(
                '${index + 1} ${context.tr('de')} $total',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant),
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= index ? cs.primary : cs.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (i < total - 1) const SizedBox(width: 4),
            ],
          ],
        ),
      ],
    );
  }
}
