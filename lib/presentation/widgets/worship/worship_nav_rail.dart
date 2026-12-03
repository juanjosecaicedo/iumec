import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'worship_tabs.dart';

/// The module's tabs as a side rail on tablets and desktop, like the app's own
/// [AdaptiveNavigationRail]; with labels beside the icons on wide screens.
class WorshipNavRail extends StatelessWidget {
  final List<WorshipTabSpec> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool extended;

  const WorshipNavRail({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
    this.extended = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(right: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        right: false,
        child: NavigationRail(
          selectedIndex: currentIndex,
          onDestinationSelected: onTap,
          extended: extended,
          minExtendedWidth: 200,
          labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
          backgroundColor: Colors.transparent,
          destinations: [
            for (final t in tabs)
              NavigationRailDestination(
                icon: Icon(t.icon),
                selectedIcon: Icon(t.activeIcon),
                label: Text(context.tr(t.labelKey)),
              ),
          ],
        ),
      ),
    );
  }
}
