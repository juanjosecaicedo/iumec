import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import '../../games/game_feel.dart';

/// "Empujón" to someone who has not answered today; once a day for each.
class FriendNudgeButton extends StatelessWidget {
  final FriendPlayer player;
  final bool enabled;

  const FriendNudgeButton({super.key, required this.player, required this.enabled});

  Future<void> _nudge(BuildContext context) async {
    final provider = context.read<FriendChallengeProvider>();
    GameFeel.solo(GameSound.snap);
    GameFeel.light();
    if (await provider.nudge(player.memberId) || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(provider.actionError ?? ''))));
  }

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final busy = context.watch<FriendChallengeProvider>().busy;
    final sent = player.nudged;
    return TextButton(
      onPressed: sent || !enabled || busy ? null : () => _nudge(context),
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        backgroundColor: GamePalette.streakDay,
        foregroundColor: Colors.white,
        // While another is being sent it keeps its color.
        disabledBackgroundColor: sent || !enabled ? c.soft : GamePalette.streakDay,
        disabledForegroundColor: sent || !enabled ? c.muted : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GamePalette.text(15, weight: FontWeight.w700),
      ),
      child: Text(context.tr(sent ? 'Enviado' : 'Empujón')),
    );
  }
}
