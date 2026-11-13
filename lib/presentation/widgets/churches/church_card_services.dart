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
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                  color: isPrimary
                      ? (isDark
                            ? const Color(0xFF064E3B).withValues(alpha: 0.45)
                            : const Color(0xFFECFDF5))
                      : cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isPrimary
                        ? (isDark
                              ? const Color(0xFF10B981).withValues(alpha: 0.5)
                              : const Color(0xFFA7F3D0))
                        : cs.outlineVariant,
                  ),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
                    color: isPrimary
                        ? (isDark
                              ? const Color(0xFF6EE7B7)
                              : const Color(0xFF065F46))
                        : cs.onSurface,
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
