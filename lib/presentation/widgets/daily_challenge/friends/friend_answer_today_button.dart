import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_challenge_provider.dart';
import '../../../screens/daily_challenge/daily_challenge_play.dart';
import '../../../screens/daily_challenge/daily_challenge_routes.dart';
import '../../games/game_feel.dart';
import 'friend_main_button.dart';

/// "Responder el reto de hoy" while there is a question left today.
class FriendAnswerTodayButton extends StatelessWidget {
  final Color tone;
  final EdgeInsets padding;

  const FriendAnswerTodayButton({super.key, required this.tone, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<DailyChallengeProvider>().today?.current;
    if (current == null) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: FriendMainButton(
        label: context.tr('Responder el reto de hoy'),
        tone: tone,
        onPressed: () {
          GameFeel.solo(GameSound.tap);
          pushDailyChallenge(context, dailyChallengePlayScreen(current));
        },
      ),
    );
  }
}
