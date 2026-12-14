import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_challenge_extras_provider.dart';

/// Week, month or all time, as one segmented pill.
class ChallengeRankTabs extends StatelessWidget {
  final DailyChallengeExtrasProvider provider;

  const ChallengeRankTabs({super.key, required this.provider});

  static const _periods = [('week', 'Semana'), ('month', 'Mes'), ('all', 'Siempre')];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        for (final (period, label) in _periods)
          Expanded(
            child: Semantics(
              selected: provider.period == period,
              button: true,
              child: Material(
                color: provider.period == period ? cs.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: provider.period == period ? null : () => provider.loadRanking(period),
                  child: SizedBox(
                    height: 44,
                    child: Center(
                      child: Text(
                        context.tr(label),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: provider.period == period ? cs.primary : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
