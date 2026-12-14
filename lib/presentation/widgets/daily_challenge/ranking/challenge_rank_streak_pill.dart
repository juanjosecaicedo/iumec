import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_challenge_provider.dart';

/// The member's streak in the app bar of the ranking.
class ChallengeRankStreakPill extends StatelessWidget {
  const ChallengeRankStreakPill({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final streak = context.watch<DailyChallengeProvider>().stats.currentStreak;
    return Semantics(
      label: context.tr('Racha {n} días').replaceAll('{n}', '$streak'),
      excludeSemantics: true,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), border: Border.all(color: cs.outlineVariant)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.local_fire_department_outlined, size: 16, color: cs.onSurface),
          const SizedBox(width: 4),
          Text('$streak', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        ]),
      ),
    );
  }
}
