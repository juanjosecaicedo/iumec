import 'package:material_ui/material_ui.dart';
import 'common/worship_responsive.dart';
import 'worship_bottom_nav.dart';
import 'worship_nav_rail.dart';
import 'worship_tabs.dart';

/// The module's tabs: bottom bar on phones, side rail from tablet width (with
/// labels beside the icons on wide screens), as the app's main navigation does.
/// Tabs are built the first time they are opened and then kept.
class WorshipHomeLayout extends StatelessWidget {
  final List<WorshipTabSpec> tabs;
  final int index;
  final Set<int> visited;
  final ValueChanged<int> onTap;

  const WorshipHomeLayout({
    super.key,
    required this.tabs,
    required this.index,
    required this.visited,
    required this.onTap,
  });

  /// Wide enough for the rail with labels beside the icons.
  static const _extendedRail = 1200.0;

  @override
  Widget build(BuildContext context) {
    final stack = IndexedStack(
      index: index,
      children: [
        for (var i = 0; i < tabs.length; i++)
          visited.contains(i) ? tabs[i].builder(context) : const SizedBox.shrink(),
      ],
    );
    return LayoutBuilder(
      builder: (context, c) {
        final rail = c.maxWidth >= WorshipWidths.rail;
        return Scaffold(
          body: rail
              ? Row(
                  children: [
                    WorshipNavRail(
                      tabs: tabs,
                      currentIndex: index,
                      onTap: onTap,
                      extended: c.maxWidth >= _extendedRail,
                    ),
                    Expanded(child: stack),
                  ],
                )
              : stack,
          bottomNavigationBar: rail
              ? null
              : WorshipBottomNav(tabs: tabs, currentIndex: index, onTap: onTap),
        );
      },
    );
  }
}
