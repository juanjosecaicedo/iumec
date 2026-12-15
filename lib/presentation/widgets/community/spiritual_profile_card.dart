import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/spiritual_profile.dart';

class SpiritualProfileCard extends StatelessWidget {
  final SpiritualProfile profile;
  const SpiritualProfileCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final m = profile.milestones;
    final chips = [
      (m.madeDecision, context.tr('Decisión de fe'), Icons.favorite_outline),
      (m.baptized, context.tr('Bautizado'), Icons.water_drop_outlined),
      (m.isPastor, context.tr('Pastor'), Icons.workspace_premium_outlined),
      (m.teamsCount > 0, '${m.teamsCount} ${context.tr('Equipos')}', Icons.groups_outlined),
      (profile.challengeAccuracy != null, _challenge(context), Icons.menu_book_outlined),
    ];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(context.tr('Perfil Espiritual'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
                  child: Text('${profile.score} pts',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in chips)
                  Chip(
                    avatar: Icon(
                      c.$3,
                      size: 16,
                      color: c.$1 ? cs.onSurface : cs.onSurfaceVariant,
                    ),
                    label: Text(
                      c.$2,
                      style: TextStyle(
                        fontSize: 12,
                        color: c.$1 ? cs.onSurface : cs.onSurfaceVariant,
                        fontWeight: c.$1 ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    backgroundColor: c.$1
                        ? cs.surfaceContainer
                        : cs.surfaceContainerLow,
                    side: BorderSide.none,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Correct answers in the daily challenge, which counts in the spiritual score.
  String _challenge(BuildContext context) {
    final accuracy = profile.challengeAccuracy;
    if (accuracy == null) return context.tr('Reto diario');
    return context.tr('Reto diario: {n} % de aciertos').replaceAll('{n}', '$accuracy');
  }
}
