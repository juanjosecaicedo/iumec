import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// "Where do your points come from?", folded by default: each item the API
/// sends with its points, largest first.
class SpiritualBreakdownSection extends StatelessWidget {
  final Map<String, int> breakdown;
  const SpiritualBreakdownSection({super.key, required this.breakdown});

  /// Spanish names for the keys the API sends; translated with [AppStrings].
  static const _names = {
    'daily_challenge': 'Reto diario',
    'event_attendance': 'Asistencia a eventos',
    'service_attendance': 'Asistencia a cultos',
    'team': 'Equipos',
    'teams': 'Equipos',
    'baptized': 'Bautismo',
    'baptism': 'Bautismo',
    'decision': 'Decisión de fe',
    'faith_decision': 'Decisión de fe',
    'pastor': 'Pastor',
    'seniority': 'Antigüedad',
  };

  /// The key's name, or for an unknown key its words ("new_thing" → "New thing").
  static String _label(BuildContext context, String key) {
    final name = _names[key.trim().toLowerCase()];
    if (name != null) return context.tr(name);
    final words = key.replaceAll(RegExp(r'[_\-]+'), ' ').trim();
    if (words.isEmpty) return key;
    return words[0].toUpperCase() + words.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = breakdown.entries.where((e) => e.value != 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (items.isEmpty) return const SizedBox.shrink();

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 4),
        shape: Border(top: BorderSide(color: cs.outlineVariant)),
        collapsedShape: Border(top: BorderSide(color: cs.outlineVariant)),
        title: Text(
          context.tr('¿De dónde salen tus puntos?'),
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface),
        ),
        children: [
          for (final e in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(children: [
                Expanded(
                  child: Text(_label(context, e.key), style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                ),
                Text('${e.value} ${context.tr(e.value == 1 ? 'pt' : 'pts')}',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface)),
              ]),
            ),
        ],
      ),
    );
  }
}
