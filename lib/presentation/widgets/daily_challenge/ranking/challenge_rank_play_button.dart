import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../providers/daily_challenge_extras_provider.dart';
import '../../../providers/daily_challenge_provider.dart';
import '../../../screens/daily_challenge/daily_challenge_play.dart';
import '../../../screens/daily_challenge/daily_challenge_routes.dart';
import '../../games/stage/game_button.dart';
import '../adaptive/challenge_sections.dart';

/// Back to the challenge: today's next question when there is one (after
/// someone passed the member it invites to get the place back), or the
/// challenge itself when today is done.
class ChallengeRankPlayButton extends StatelessWidget {
  final DailyChallengeExtrasProvider provider;

  const ChallengeRankPlayButton({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<DailyChallengeProvider>().today?.current;
    final fell = provider.rankMotion?.fell ?? false;
    final label = current == null
        ? context.tr('Volver al reto')
        : context.tr(fell ? 'Responder hoy y recuperarlo' : 'Responder el reto de hoy');

    void go() {
      if (current != null) {
        pushDailyChallenge(context, dailyChallengePlayScreen(current));
      } else if (!ChallengeSectionScope.open(context, ChallengeSection.today)) {
        Navigator.of(context).maybePop();
      }
    }

    final dawn = LuminaFaithDesignSystem.dawn(context);
    return GameButton(label: label, color: dawn.action, textColor: dawn.onAction, onPressed: go);
  }
}
