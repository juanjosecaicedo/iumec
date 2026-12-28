import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_list_row.dart';
import '../../member_avatar/avatar_ring.dart';
import '../../member_avatar/member_avatar_view.dart';
import '../../member_avatar/precache_avatars.dart';
import '../../ranking/rank_row.dart';
import 'league_banner.dart';
import 'league_zone_line.dart';

/// The member's group of the week: the places that go up in green, the
/// member's in the color of their division.
class LeaguePanel extends StatelessWidget {
  final ChallengeLeague league;

  const LeaguePanel({super.key, required this.league});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final rows = league.joined ? league.rows : const <ChallengeLeagueRow>[];
    precacheAvatars(context, rows.map((r) => r.avatarUrl), AvatarRing.innerSize(40));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LeagueBanner(league: league),
      const SizedBox(height: 12),
      for (final (i, row) in rows.indexed) ...[
        if (row.zone == 'demote' && (i == 0 || rows[i - 1].zone != 'demote'))
          LeagueZoneLine(up: false, label: context.tr('Bajan los últimos {n}').replaceAll('{n}', '${league.demote}')),
        GameAnimated(GameMove.up, delay: Duration(milliseconds: 40 * i.clamp(0, 12)), child: _row(context, c, i, row)),
        if (row.zone == 'promote' && i + 1 < rows.length && rows[i + 1].zone != 'promote') LeagueZoneLine(up: true, label: _goesTo(context)),
      ],
      const SizedBox(height: 8),
      Text(
        context.tr('Cuentan los puntos que ganas de lunes a domingo, misiones incluidas.'),
        style: GamePalette.text(13, height: 19 / 13, color: c.muted),
      ),
    ]);
  }

  String _goesTo(BuildContext context) => league.division < league.divisions.length
      ? context.tr('Hasta aquí suben a {name}').replaceAll('{name}', league.divisions[league.division])
      : context.tr('Suben los primeros {n}').replaceAll('{n}', '${league.promote}');

  Widget _row(BuildContext context, GameColors c, int i, ChallengeLeagueRow row) => GameListRow(
        place: '${row.rank}',
        leading: MemberAvatarView(
          name: row.displayName,
          url: row.avatarUrl,
          size: 40,
          background: LuminaFaithDesignSystem.wordTone(i),
          foreground: Colors.white,
          ringColor: LuminaFaithDesignSystem.wordTone(i),
        ),
        title: row.isMe ? context.tr('Tú') : row.displayName,
        detail: row.churchName,
        value: rankFigure(row.points),
        fill: row.zone == 'promote' ? c.rightSoft : null,
        mine: row.isMe ? GamePalette.leagueScene(league.division).sky : null,
      );
}
