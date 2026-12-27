import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'rank_backdrop.dart';
import 'rank_models.dart';
import 'rank_podium.dart';
import 'rank_skin.dart';

/// The stage of a ranking: the bar and the periods on top and the podium
/// standing on its lower edge.
class RankStage extends StatelessWidget {
  final RankSkin skin;
  final Object stageId;
  final List<RankEntry> podium;
  final Widget bar;
  final Widget tabs;
  final EdgeInsets padding;
  final bool wide;

  const RankStage({super.key, required this.skin, required this.stageId, required this.podium, required this.bar, required this.tabs, required this.padding, required this.wide});

  @override
  Widget build(BuildContext context) => ClipRect(
        child: ColoredBox(
          color: skin.stage(context),
          child: Stack(fit: StackFit.expand, children: [
            RankBackdrop(skin: skin, colors: LuminaFaithDesignSystem.wordSky(context)),
            Padding(
              padding: padding,
              child: Column(children: [
                bar,
                SizedBox(height: wide ? 12 : 6),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: wide ? 0 : 12),
                  child: ConstrainedBox(constraints: BoxConstraints(maxWidth: wide ? 420 : 500), child: tabs),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: wide ? 0 : 12),
                      // With large letters the podium shrinks instead of overflowing.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.bottomCenter,
                        child: SizedBox(width: wide ? 500 : 350, child: RankPodium(skin: skin, podium: podium, playId: stageId, scale: wide ? 1.45 : 1)),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ]),
        ),
      );
}
