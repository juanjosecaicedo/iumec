import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../screens/daily_challenge/daily_challenge_ranking_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_routes.dart';
import '../../games/game_feel.dart';
import '../../games/stage/game_button.dart';

/// To the ranking, or back when the church hides it or it was practice.
class ReviewButton extends StatelessWidget {
  final bool ranking;

  const ReviewButton({super.key, required this.ranking});

  @override
  Widget build(BuildContext context) {
    final dawn = LuminaFaithDesignSystem.dawn(context);
    return GameButton(
      label: context.tr(ranking ? 'Ver ranking' : 'Volver'),
      height: 58,
      radius: 18,
      fontSize: 17,
      weight: FontWeight.w800,
      color: dawn.action,
      textColor: dawn.onAction,
      onPressed: () {
        GameFeel.solo(GameSound.tap);
        ranking ? replaceDailyChallenge(context, const DailyChallengeRankingScreen()) : Navigator.of(context).maybePop();
      },
    );
  }
}
