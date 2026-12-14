import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_challenge_extras_provider.dart';
import '../../../providers/daily_challenge_provider.dart';
import '../../../screens/daily_challenge/daily_challenge_play.dart';
import '../../../screens/daily_challenge/daily_challenge_routes.dart';
import '../adaptive/challenge_sections.dart';

/// Back to the challenge: today's next question when there is one (the main,
/// green button, which after someone passed the member invites to get the
/// place back), or the challenge itself when today is done.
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

    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: current != null
          ? FilledButton(
              onPressed: go,
              style: FilledButton.styleFrom(shape: shape),
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            )
          : OutlinedButton(
              onPressed: go,
              style: OutlinedButton.styleFrom(shape: shape),
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            ),
    );
  }
}
