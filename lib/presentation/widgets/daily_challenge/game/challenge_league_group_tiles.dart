import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_groups.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import '../league/challenge_league_emblem.dart';
import 'challenge_game_tile.dart';

/// The member's league place and cell competition, side by side.
class ChallengeLeagueGroupTiles extends StatelessWidget {
  final ChallengeLeague league;
  final ChallengeGroupSummary? group;
  final VoidCallback onLeague;
  final VoidCallback onGroup;

  const ChallengeLeagueGroupTiles({
    super.key,
    required this.league,
    required this.group,
    required this.onLeague,
    required this.onGroup,
  });

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      if (league.enabled) _league(context),
      if (group != null) _group(context, group!),
    ];
    if (tiles.isEmpty) return const SizedBox.shrink();

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, tile) in tiles.indexed) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: tile),
          ],
        ],
      ),
    );
  }

  Widget _league(BuildContext context) {
    final name = context.tr('Liga {name}').replaceAll('{name}', league.divisionName);
    final emblem = ChallengeLeagueEmblem(level: league.division, size: 36, state: LeagueEmblemState.current);
    if (!league.joined || league.rank == null) {
      return ChallengeGameTile(label: name, value: '—', hint: context.tr('Responde hoy para entrar a tu liga'), onTap: onLeague, trailing: emblem);
    }
    return ChallengeGameTile(
      label: name,
      value: '#${league.rank}',
      valueSuffix: context.tr('de {n}').replaceAll('{n}', '${league.total}'),
      tag: switch (league.zone) {
        'promote' => context.tr('Zona de ascenso'),
        'demote' => context.tr('Zona de descenso'),
        _ => null,
      },
      tagActive: league.zone == 'promote',
      onTap: onLeague,
      trailing: emblem,
    );
  }

  Widget _group(BuildContext context, ChallengeGroupSummary g) => ChallengeGameTile(
        label: g.groupName,
        value: '${g.rank}.º',
        valueSuffix: context.tr('de {n}').replaceAll('{n}', '${g.total}'),
        hint: context
            .tr('{done} de {total} respondieron hoy')
            .replaceAll('{done}', '${g.answeredToday}')
            .replaceAll('{total}', '${g.membersCount}'),
        onTap: onGroup,
      );
}
