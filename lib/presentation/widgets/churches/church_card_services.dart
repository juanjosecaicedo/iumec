import 'package:material_ui/material_ui.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../domain/entities/church_service.dart';

import '../../../core/l10n/app_strings.dart';
class ChurchCardServices extends StatelessWidget {
  final List<ChurchService> services;
  const ChurchCardServices({super.key, required this.services});

  @override
  Widget build(BuildContext context) {
    final chips = groupChurchServices(services);
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('CULTOS Y REUNIONES:'),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: cs.onSurfaceVariant,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        if (chips.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: chips.asMap().entries.map((entry) {
              final index = entry.key;
              final text = entry.value;
              final isPrimary =
                  index == 0 || text.toLowerCase().contains('domingo');
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPrimary ? cs.surfaceContainer : cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isPrimary ? cs.outline : cs.outlineVariant,
                  ),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
                    color: cs.onSurface,
                  ),
                ),
              );
            }).toList(),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Text(
              context.tr('Horarios a consultar en sede'),
              style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}
