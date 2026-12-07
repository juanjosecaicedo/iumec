import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';

/// Streak milestones, reached ones highlighted.
class ChallengeMilestoneList extends StatelessWidget {
  final List<ChallengeMilestone> milestones;
  final int current;

  const ChallengeMilestoneList({super.key, required this.milestones, required this.current});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('Hitos'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        for (final m in milestones)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: m.reached ? cs.primaryContainer : cs.surfaceContainer,
              child: Text('${m.days}', style: TextStyle(fontWeight: FontWeight.w800, color: m.reached ? cs.primary : cs.onSurfaceVariant)),
            ),
            title: Text(context.tr('{n} días seguidos').replaceAll('{n}', '${m.days}'), style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: Text(
              m.reached
                  ? context.tr('Logrado')
                  : context.tr('Faltan {n}').replaceAll('{n}', '${(m.days - current).clamp(0, m.days)}'),
              style: TextStyle(fontWeight: FontWeight.w700, color: m.reached ? cs.primary : cs.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}
