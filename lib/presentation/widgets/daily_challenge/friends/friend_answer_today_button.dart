import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_challenge_provider.dart';
import '../../../screens/daily_challenge/daily_challenge_play.dart';
import '../../../screens/daily_challenge/daily_challenge_routes.dart';

/// "Responder el reto de hoy" while there is a question left today.
class FriendAnswerTodayButton extends StatelessWidget {
  const FriendAnswerTodayButton({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<DailyChallengeProvider>().today?.current;
    if (current == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: FilledButton(
        onPressed: () => pushDailyChallenge(context, dailyChallengePlayScreen(current)),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        child: Text(context.tr('Responder el reto de hoy')),
      ),
    );
  }
}
