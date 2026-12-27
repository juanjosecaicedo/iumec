import 'package:material_ui/material_ui.dart';
import '../../../core/game_audio/game_sound.dart';
import '../../../domain/entities/daily_challenge_progress.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/daily_challenge/celebration/celebration_view.dart';
import '../../widgets/games/game_feel.dart';

/// A celebration of a streak milestone, a badge or a spent freeze: full
/// screen on phones, a dialog over the module on tablets and computers. Both
/// can share the achievement.
class DailyChallengeCelebrationScreen extends StatefulWidget {
  final ChallengeEvent event;

  const DailyChallengeCelebrationScreen({super.key, required this.event});

  /// Shows [event] over everything and waits until the member closes it.
  static Future<void> show(BuildContext context, ChallengeEvent event) {
    if (ChallengeBreakpoints.isWide(MediaQuery.sizeOf(context).width)) {
      _feel(event);
      return showDialog<void>(context: context, builder: (_) => _CelebrationDialog(event: event));
    }
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        fullscreenDialog: true,
        pageBuilder: (_, _, _) => DailyChallengeCelebrationScreen(event: event),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  /// The flame or the star of the badge and then the fanfare; a spent shield
  /// only clicks into place.
  static void _feel(ChallengeEvent event) {
    GameFeel.strong();
    final first = switch (event.type) {
      ChallengeEvent.milestone => GameSound.flame,
      ChallengeEvent.badgeEarned => GameSound.star,
      _ => GameSound.snap,
    };
    GameFeel.solo(first, step: 1);
    if (first == GameSound.snap) return;
    Future<void>.delayed(const Duration(milliseconds: 420), () => GameFeel.solo(GameSound.victory));
  }

  @override
  State<DailyChallengeCelebrationScreen> createState() => _CelebrationScreenState();
}

class _CelebrationScreenState extends State<DailyChallengeCelebrationScreen> {
  @override
  void initState() {
    super.initState();
    DailyChallengeCelebrationScreen._feel(widget.event);
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: CelebrationView(event: widget.event));
}

/// The same celebration in a 480 px dialog.
class _CelebrationDialog extends StatelessWidget {
  final ChallengeEvent event;

  const _CelebrationDialog({required this.event});

  @override
  Widget build(BuildContext context) => Dialog(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: CelebrationView(event: event, dialog: true),
        ),
      );
}
