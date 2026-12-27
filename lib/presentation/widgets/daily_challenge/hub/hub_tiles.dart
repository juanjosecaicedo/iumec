import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_groups.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import '../badges/badge_look.dart';
import '../badges/badge_medal.dart';
import 'hub_league_shield.dart';
import 'hub_tile.dart';

/// The league, the badges and the cell competition, two to a row.
class HubTiles extends StatelessWidget {
  final ChallengeProgress progress;
  final VoidCallback onLeague;
  final VoidCallback onBadges;
  final VoidCallback onGroup;

  const HubTiles({super.key, required this.progress, required this.onLeague, required this.onBadges, required this.onGroup});

  /// There is nothing to show: the church has all three turned off.
  static bool empty(ChallengeProgress p) => !p.league.enabled && !p.badges.enabled && p.group == null;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      if (progress.league.enabled) _league(context, progress.league),
      if (progress.badges.enabled) _badges(context, progress.badges),
      if (progress.group != null) _group(context, progress.group!),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < tiles.length; i += 2) ...[
        if (i > 0) const SizedBox(height: 12),
        if (i + 1 < tiles.length)
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: 12),
              Expanded(child: tiles[i + 1]),
            ]),
          )
        else
          tiles[i],
      ],
    ]);
  }

  Widget _league(BuildContext context, ChallengeLeague league) {
    final playing = league.joined && league.rank != null;
    return HubTile(
      color: GamePalette.amber,
      picture: HubLeagueShield(level: league.division),
      label: context.tr('Liga {name}').replaceAll('{name}', league.divisionName),
      value: playing ? '#${league.rank} ${context.tr('de {n}').replaceAll('{n}', '${league.total}')}' : context.tr('Aún no entras'),
      hint: context.tr(!playing
          ? 'Responde hoy para entrar a tu liga'
          : switch (league.zone) {
              'promote' => 'Vas a subir de liga',
              'demote' => 'Estás en zona de descenso',
              _ => 'Suma puntos para subir',
            }),
      onTap: onLeague,
    );
  }

  Widget _badges(BuildContext context, ChallengeBadgesSummary b) {
    final left = b.nextRemaining ?? 0;
    return HubTile(
      color: GamePalette.blue,
      picture: Container(
        width: 64,
        height: 64,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: BadgeMedal(badge: b.nextBadge, width: 44),
      ),
      label: context.tr('Insignias'),
      value: context.tr(b.earned == 1 ? '1 ganada' : '{n} ganadas').replaceAll('{n}', '${b.earned}'),
      hint: b.nextName == null
          ? context.tr('Las tienes todas')
          : '${b.nextName} ${BadgeLook.roman(b.nextLevel)}, ${context.tr(left == 1 ? 'a 1 paso' : 'te faltan {n}').replaceAll('{n}', '$left')}',
      onTap: onBadges,
    );
  }

  Widget _group(BuildContext context, ChallengeGroupSummary g) => HubTile(
        color: LuminaFaithDesignSystem.wordTone(2),
        picture: const Icon(Icons.groups_outlined, size: 58, color: Colors.white),
        label: g.groupName,
        value: '${g.rank}.º ${context.tr('de {n}').replaceAll('{n}', '${g.total}')}',
        hint: context.tr('{done} de {total} respondieron hoy').replaceAll('{done}', '${g.answeredToday}').replaceAll('{total}', '${g.membersCount}'),
        onTap: onGroup,
      );
}
