import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'worship_responsive.dart';

/// A bar under the content (save buttons, a chart's controls): its background
/// spans the screen and its contents line up with the centered body.
class WorshipResponsiveBar extends StatelessWidget {
  final double maxWidth;
  final Widget child;

  const WorshipResponsiveBar({
    super.key,
    this.maxWidth = WorshipWidths.list,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth <= maxWidth
          ? child
          : ColoredBox(
              color: Theme.of(context).colorScheme.surface,
              child: Center(
                heightFactor: 1,
                child: SizedBox(width: math.min(maxWidth, c.maxWidth), child: child),
              ),
            ),
    );
  }
}

/// [Scaffold] for the worship module: the body and the bottom bar follow
/// [maxWidth] on large screens; the app bar keeps the full width.
class WorshipScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final double maxWidth;

  const WorshipScaffold({
    super.key,
    this.appBar,
    this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.maxWidth = WorshipWidths.list,
  });

  @override
  Widget build(BuildContext context) {
    final body = this.body;
    final bar = bottomNavigationBar;
    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      body: body == null ? null : WorshipResponsiveBody(maxWidth: maxWidth, child: body),
      bottomNavigationBar: bar == null ? null : WorshipResponsiveBar(maxWidth: maxWidth, child: bar),
    );
  }
}
