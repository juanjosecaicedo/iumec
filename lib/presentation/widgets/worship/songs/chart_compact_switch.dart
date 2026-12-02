import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// "Vista compacta" row: bold title, gray description and the switch.
class ChartCompactSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const ChartCompactSwitch({
    super.key,
    required this.value,
    required this.onChanged,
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
                    context.tr('Vista compacta'),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 20 / 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    context.tr('Oculta los estribillos repetidos'),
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
