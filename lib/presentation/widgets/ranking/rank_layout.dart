import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'rank_banner.dart';
import 'rank_models.dart';
import 'rank_panel.dart';
import 'rank_show.dart';
import 'rank_skin.dart';
import 'rank_stage.dart';

/// What each game puts in its ranking.
typedef RankParts = ({Widget bar, Widget tabs, Widget scope, Widget? note, Widget button, RankWords words});

/// Phones and tablets in portrait: the stage above and the list in a panel
/// over its edge, with the button always in sight. Tablets in landscape and
/// computers: one beside the other.
class RankLayout extends StatelessWidget {
  final RankSkin skin;
  final Object stageId;
  final RankShow show;
  final List<RankEntry> podium;
  final List<RankEntry> rows;
  final RankParts parts;

  const RankLayout({super.key, required this.skin, required this.stageId, required this.show, required this.podium, required this.rows, required this.parts});

  static const double _stageHeight = 374;
  static const double _overlap = 24;

  /// Below it the list would not fit under the stage: everything scrolls.
  static const double _tall = 700;

  @override
  Widget build(BuildContext context) {
    final surface = GamePalette.of(context).panel;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: skin.isWords && !dark ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Material(
        color: surface,
        child: LayoutBuilder(builder: (context, box) {
          final top = MediaQuery.paddingOf(context).top;
          if (ChallengeBreakpoints.isWide(box.maxWidth)) {
            return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: _stage(EdgeInsets.fromLTRB(32, top + 24, 32, 0), wide: true)),
              Expanded(child: SafeArea(left: false, child: Center(child: _panel(RankPanelFit.wide)))),
            ]);
          }
          final stage = SizedBox(height: _stageHeight + top, child: _stage(EdgeInsets.fromLTRB(8, top + 10, 8, _overlap), wide: false));
          Widget sheet(RankPanelFit fit) => Container(
                margin: EdgeInsets.only(top: _stageHeight + top - _overlap),
                decoration: BoxDecoration(color: surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
                alignment: Alignment.topCenter,
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: _panel(fit)),
              );
          return SafeArea(
            top: false,
            child: box.maxHeight >= _tall
                ? Stack(fit: StackFit.expand, children: [Align(alignment: Alignment.topCenter, child: stage), sheet(RankPanelFit.fill)])
                : Column(children: [
                    Expanded(child: SingleChildScrollView(child: Stack(children: [stage, sheet(RankPanelFit.flow)]))),
                    Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), child: parts.button),
                  ]),
          );
        }),
      ),
    );
  }

  Widget _stage(EdgeInsets padding, {required bool wide}) =>
      RankStage(skin: skin, stageId: stageId, podium: podium, bar: parts.bar, tabs: parts.tabs, padding: padding, wide: wide);

  Widget _panel(RankPanelFit fit) => RankPanel(skin: skin, stageId: stageId, show: show, rows: rows, parts: parts, fit: fit);
}
