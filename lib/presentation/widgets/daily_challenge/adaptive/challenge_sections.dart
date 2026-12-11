import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_groups.dart';
import '../game/challenge_glyph.dart';

/// The parts of the module that get their own place in the menu on tablets
/// and computers.
enum ChallengeSection { today, streak, missions, league, ranking, groups, badges, friends }

extension ChallengeSectionLabel on ChallengeSection {
  String label(BuildContext context) => context.tr(switch (this) {
        ChallengeSection.today => 'Hoy',
        ChallengeSection.streak => 'Racha',
        ChallengeSection.missions => 'Misiones',
        ChallengeSection.league => 'Liga',
        ChallengeSection.ranking => 'Ranking',
        ChallengeSection.groups => 'Células',
        ChallengeSection.badges => 'Insignias',
        ChallengeSection.friends => 'Amigos',
      });

  Widget icon(Color color, {double size = 20}) => switch (this) {
        ChallengeSection.streak => ChallengeGlyph(ChallengeGlyphKind.flame, size: size, color: color),
        ChallengeSection.missions => ChallengeGlyph(ChallengeGlyphKind.flag, size: size, color: color),
        ChallengeSection.badges => ChallengeGlyph(ChallengeGlyphKind.medal, size: size, color: color),
        ChallengeSection.today => Icon(Icons.home_outlined, size: size, color: color),
        ChallengeSection.league => Icon(Icons.insights_outlined, size: size, color: color),
        ChallengeSection.ranking => Icon(Icons.emoji_events_outlined, size: size, color: color),
        ChallengeSection.groups => Icon(Icons.groups_outlined, size: size, color: color),
        ChallengeSection.friends => Icon(Icons.people_outline, size: size, color: color),
      };
}

/// The sections the church has turned on.
List<ChallengeSection> visibleChallengeSections(ChallengeProgress? progress, {required bool ranking}) => [
        ChallengeSection.today,
        if (progress != null) ...[
          ChallengeSection.streak,
          if (progress.missions.enabled) ChallengeSection.missions,
          if (progress.league.enabled) ChallengeSection.league,
          if (ranking) ChallengeSection.ranking,
          if (progress.group != null) ChallengeSection.groups,
          if (progress.badges.enabled) ChallengeSection.badges,
          if (progress.friends != null) ChallengeSection.friends,
        ] else if (ranking)
          ChallengeSection.ranking,
      ];

/// Lets the hub's cards open a section in place when the module shows its
/// menu (tablets and computers) instead of pushing a new screen.
class ChallengeSectionScope extends InheritedWidget {
  final ValueChanged<ChallengeSection> onOpen;

  const ChallengeSectionScope({super.key, required this.onOpen, required super.child});

  /// Opens [section] in place; false when there is no menu (phones).
  static bool open(BuildContext context, ChallengeSection section) {
    final scope = context.getInheritedWidgetOfExactType<ChallengeSectionScope>();
    scope?.onOpen(section);
    return scope != null;
  }

  @override
  bool updateShouldNotify(ChallengeSectionScope oldWidget) => false;
}
