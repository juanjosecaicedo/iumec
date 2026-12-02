import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../bottom_nav_item.dart';
import 'worship_tabs.dart';

/// Same flat bar as the app's main one, with the module's own tabs.
class WorshipBottomNav extends StatelessWidget {
  final List<WorshipTabSpec> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const WorshipBottomNav({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outline, width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                BottomNavItem(
                  index: i,
                  currentIndex: currentIndex,
                  icon: tabs[i].icon,
                  activeIcon: tabs[i].activeIcon,
                  label: context.tr(tabs[i].labelKey),
                  onTap: onTap,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
