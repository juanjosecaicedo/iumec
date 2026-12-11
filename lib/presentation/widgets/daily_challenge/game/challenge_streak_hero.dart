import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import 'challenge_glyph.dart';

/// The flame, the days in a row and the best streak.
class ChallengeStreakHero extends StatelessWidget {
  final ChallengeStreakInfo streak;

  const ChallengeStreakHero({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final on = streak.current > 0;

    return Column(children: [
      CircleAvatar(
        radius: 44,
        backgroundColor: on ? cs.primaryContainer : cs.surfaceContainer,
        child: ChallengeGlyph(ChallengeGlyphKind.flame, size: 44, color: on ? cs.primary : cs.onSurfaceVariant),
      ),
      const SizedBox(height: 8),
      Text(
        context.tr('{n} días').replaceAll('{n}', '${streak.current}'),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 40, height: 1.15, fontWeight: FontWeight.w800),
      ),
      Text(
        context.tr('Tu mejor racha: {n} días').replaceAll('{n}', '${streak.best}'),
        textAlign: TextAlign.center,
        style: TextStyle(color: cs.onSurfaceVariant),
      ),
    ]);
  }
}
