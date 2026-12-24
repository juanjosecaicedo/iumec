import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import 'bottom_nav_center_button.dart';
import 'bottom_nav_item.dart';
import 'chat_unread_builder.dart';
import 'navigation_tab_indices.dart';

/// Flat, white bottom navigation bar (Instagram-like) with a center action
/// button for "Registro" (Member Registration) and access to Inicio, Sedes,
/// Citas and Chat, with the messages not read yet over its icon. Only the
/// active tab uses the brand green.
class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: cs.outline, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              BottomNavItem(
                index: 0,
                currentIndex: currentIndex,
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: context.tr('Inicio'),
                onTap: onTap,
              ),
              BottomNavItem(
                index: 1,
                currentIndex: currentIndex,
                icon: Icons.home_work_outlined,
                activeIcon: Icons.home_work,
                label: context.tr('Sedes'),
                onTap: onTap,
              ),
              BottomNavCenterButton(
                isSelected: currentIndex == 2,
                label: context.tr('Registro'),
                onTap: () => onTap(2),
              ),
              BottomNavItem(
                index: 3,
                currentIndex: currentIndex,
                icon: Icons.calendar_month_outlined,
                activeIcon: Icons.calendar_month,
                label: context.tr('Citas'),
                onTap: onTap,
              ),
              ChatUnreadBuilder(
                builder: (context, unread) => BottomNavItem(
                  index: NavigationTabIndex.chats,
                  currentIndex: currentIndex,
                  icon: Icons.chat_bubble_outline,
                  activeIcon: Icons.chat_bubble,
                  label: context.tr('Chat'),
                  badge: unread,
                  onTap: onTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
