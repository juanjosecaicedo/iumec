import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_assignment.dart';

/// "Voz principal · Diriges la alabanza" block of the invitation card.
class AgendaPositionBox extends StatelessWidget {
  final WorshipAssignment assignment;
  const AgendaPositionBox(this.assignment, {super.key});

  /// "Diriges la alabanza · 4 canciones", or just one of the two.
  String? subtitle(BuildContext context) {
    final n = assignment.songsCount;
    final parts = [
      if (assignment.leadsWorship) context.tr('Diriges la alabanza'),
      if (n > 0) '$n ${context.tr(n == 1 ? 'canción' : 'canciones')}',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.mic_none),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assignment.positionName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                if (subtitle(context) != null)
                  Text(
                    subtitle(context)!,
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
