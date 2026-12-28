import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import 'bottom_nav_item.dart';
import 'chat_glyph.dart';
import 'chat_unread_builder.dart';
import 'floating_nav_surface.dart';
import 'navigation_tab_indices.dart';

/// Floating bottom navigation bar (Instagram-like): a capsule with icons only
/// for Inicio, Sedes, Registro (Member Registration), Citas and Chat, with the
/// messages not read yet over its icon. Glass on iPhone. Only the active tab
/// uses the brand green. The screen scrolls behind it (`extendBody`).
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
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
        child: FloatingNavSurface(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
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
              BottomNavItem(
                index: 2,
                currentIndex: currentIndex,
                icon: Icons.person_add_alt_outlined,
                activeIcon: Icons.person_add_alt_1,
                label: context.tr('Registro'),
                onTap: onTap,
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
                  glyph: (selected, color) => ChatGlyph(filled: selected, size: 25, color: color),
                  label: context.tr('Chat'),
                  badge: unread,
                  onTap: onTap,
                ),
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}
