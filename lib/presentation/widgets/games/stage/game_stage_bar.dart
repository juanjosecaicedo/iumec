import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../daily_challenge/adaptive/challenge_sections.dart';
import 'game_round_button.dart';

/// The top of a painted stage: back, the title and what goes at its right.
class GameStageBar extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  final Color color;

  /// Behind the back button, over a landscape.
  final Color buttonColor;
  final double titleSize;

  const GameStageBar({super.key, required this.title, this.actions = const [], this.color = Colors.white, this.buttonColor = Colors.transparent, this.titleSize = 20});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: Row(children: [
          if (ModalRoute.canPopOf(context) ?? false)
            GameRoundButton(
              icon: Icons.arrow_back_rounded,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              color: color,
              background: buttonColor,
              // With the module's menu on screen, back is the challenge itself.
              onPressed: () {
                if (!ChallengeSectionScope.open(context, ChallengeSection.today)) Navigator.of(context).maybePop();
              },
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              header: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(context.tr(title), maxLines: 1, style: GamePalette.title(titleSize, color: color)),
              ),
            ),
          ),
          for (final action in actions) ...[const SizedBox(width: 6), action],
        ]),
      );
}
