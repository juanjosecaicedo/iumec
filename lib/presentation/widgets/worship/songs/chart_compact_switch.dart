import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// "Vista compacta" row: bold title, gray description and the switch. The
/// texts can be changed to reuse the row for other on/off settings.
class ChartCompactSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String title;
  final String subtitle;

  const ChartCompactSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.title = 'Vista compacta',
    this.subtitle = 'Oculta los estribillos repetidos',
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(title),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 20 / 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    context.tr(subtitle),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                ],
              ),
            ),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}
