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

  /// A small line over the title.
  final String? kicker;

  /// False inside a pane, beside the list it was opened from.
  final bool back;

  const GameStageBar({super.key, required this.title, this.kicker, this.back = true, this.actions = const [], this.color = Colors.white, this.buttonColor = Colors.transparent, this.titleSize = 20});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: Row(children: [
          if (back && (ModalRoute.canPopOf(context) ?? false))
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
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (kicker != null) Text(kicker!, style: GamePalette.text(13, weight: FontWeight.w600, height: 1.1, color: color)),
                  Text(context.tr(title), maxLines: 1, style: GamePalette.title(titleSize, height: kicker == null ? null : 1.15, color: color)),
                ]),
              ),
            ),
          ),
          for (final action in actions) ...[const SizedBox(width: 6), action],
        ]),
      );
}
