import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge_groups.dart';
import '../../providers/daily_challenge_game_details_provider.dart';
import '../../widgets/daily_challenge/game/challenge_async_body.dart';
import '../../widgets/daily_challenge/game/challenge_group_standings.dart';
import '../../widgets/daily_challenge/game/challenge_my_group_card.dart';

/// The cell competitions the member's cells take part in.
class DailyChallengeGroupsScreen extends StatefulWidget {
  const DailyChallengeGroupsScreen({super.key});

  @override
  State<DailyChallengeGroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<DailyChallengeGroupsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyChallengeGameDetailsProvider>().loadGroups();
    });
  }

  List<Widget> _competition(BuildContext context, ChallengeGroupCompetition c) {
    final cs = Theme.of(context).colorScheme;
    final dates = MaterialLocalizations.of(context);
    final period = '${dates.formatShortMonthDay(c.startsOn)} – ${dates.formatShortMonthDay(c.endsOn)}';
    final status = c.status == 'finished'
        ? context.tr('Finalizada')
        : context.tr('Quedan {n} días').replaceAll('{n}', '${c.daysLeft}');

    return [
      Text(c.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
      Text('$period · $status', style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
      Text(
        c.scoring == 'average' ? context.tr('Gana la célula con mejor promedio por miembro.') : context.tr('Gana la célula con más puntos.'),
        style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
      ),
      if (c.prize != null) Text(context.tr('Premio: {prize}').replaceAll('{prize}', c.prize!), style: const TextStyle(fontSize: 14)),
      const SizedBox(height: 14),
      ChallengeMyGroupCard(competition: c),
      const SizedBox(height: 18),
      ChallengeGroupStandings(standings: c.standings),
      const SizedBox(height: 28),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final details = context.watch<DailyChallengeGameDetailsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Reto de células'))),
      body: ChallengeAsyncBody(
        data: details.groups,
        onRefresh: details.loadGroups,
        builder: (competitions) => competitions.isEmpty
            ? [
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(context.tr('Tu célula no tiene competencias activas.'), textAlign: TextAlign.center),
                ),
              ]
            : [for (final c in competitions) ..._competition(context, c)],
      ),
    );
  }
}
