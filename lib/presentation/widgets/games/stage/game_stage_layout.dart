import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../daily_challenge/adaptive/challenge_breakpoints.dart';

/// A games' screen: a stage in the color of its scene and, over its lower
/// edge, a panel with rounded corners. On phones and tablets in portrait they
/// scroll together; on tablets in landscape and computers they are the two
/// halves of the screen.
class GameStageLayout extends StatelessWidget {
  final Color color;

  /// Of the stage on phones, without the status bar.
  final double height;
  final Widget bar;

  /// What stands on the stage, below the bar; it gets whether it is wide.
  final Widget Function(bool wide) scene;
  final Widget? backdrop;
  final Widget panel;
  final Future<void> Function()? onRefresh;

  /// Side by side, a panel that grows starts at the top instead of the middle.
  final bool fromTop;

  const GameStageLayout({super.key, required this.color, required this.height, required this.bar, required this.scene, this.backdrop, required this.panel, this.onRefresh, this.fromTop = false});

  static const double overlap = 24;

  @override
  Widget build(BuildContext context) {
    final surface = GamePalette.of(context).panel;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Light icons over the dark stages, dark ones over the sunrise.
      value: ThemeData.estimateBrightnessForColor(color) == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Material(
        color: surface,
        child: LayoutBuilder(builder: (context, box) {
          if (ChallengeBreakpoints.isWide(box.maxWidth)) return _wide(context, box);
          final top = MediaQuery.paddingOf(context).top;
          final stage = height + top;
          return _refresh(Stack(children: [
            SizedBox(height: stage, child: _stage(EdgeInsets.fromLTRB(8, top + 10, 8, overlap), false)),
            Container(
              margin: EdgeInsets.only(top: stage - overlap),
              constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - stage + overlap)),
              decoration: BoxDecoration(color: surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                  child: Align(
                    alignment: Alignment.topCenter,
                    heightFactor: 1,
                    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: panel),
                  ),
                ),
              ),
            ),
          ]));
        }),
      ),
    );
  }

  Widget _refresh(Widget child) {
    final scroll = SingleChildScrollView(physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()), child: child);
    return onRefresh == null ? scroll : RefreshIndicator(onRefresh: onRefresh!, child: scroll);
  }

  Widget _stage(EdgeInsets padding, bool wide) => ClipRect(
        child: ColoredBox(
          color: color,
          child: Stack(fit: StackFit.expand, children: [
            ?backdrop,
            Padding(padding: padding, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [bar, Expanded(child: scene(wide))])),
          ]),
        ),
      );

  Widget _wide(BuildContext context, BoxConstraints box) => Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: _stage(EdgeInsets.fromLTRB(32, 24 + MediaQuery.paddingOf(context).top, 32, 24), true)),
        Expanded(
          child: _refresh(ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Align(
              alignment: fromTop ? Alignment.topCenter : Alignment.center,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 52, vertical: 56),
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: panel),
              ),
            ),
          )),
        ),
      ]);
}
