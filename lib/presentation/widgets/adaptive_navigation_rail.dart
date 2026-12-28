import 'package:material_ui/material_ui.dart';
import '../../core/l10n/app_strings.dart';
import 'chat_glyph.dart';
import 'chat_unread_builder.dart';
import 'navigation_tab_indices.dart';

/// Medium-screen (tablet 600–839px) vertical [NavigationRail] replacing
/// [BottomNavBar] per Flutter adaptive design guidelines.
class AdaptiveNavigationRail extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AdaptiveNavigationRail({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  /// The fifth destination is the chats, which live outside the first tabs.
  int? get _selectedIndex => currentIndex == NavigationTabIndex.chats
      ? 4
      : (currentIndex >= 0 && currentIndex < 4) ? currentIndex : null;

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
        child: ChatUnreadBuilder(builder: (context, unread) => NavigationRail(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => onTap(i == 4 ? NavigationTabIndex.chats : i),
          labelType: NavigationRailLabelType.all,
          backgroundColor: Colors.transparent,
          destinations: [
            NavigationRailDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: Text(context.tr('Inicio')),
            ),
            NavigationRailDestination(
              icon: const Icon(Icons.home_work_outlined),
              selectedIcon: const Icon(Icons.home_work),
              label: Text(context.tr('Sedes')),
            ),
            NavigationRailDestination(
              icon: const Icon(Icons.person_add_alt_outlined),
              selectedIcon: const Icon(Icons.person_add_alt_1),
              label: Text(context.tr('Registro')),
            ),
            NavigationRailDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: const Icon(Icons.calendar_month),
              label: Text(context.tr('Citas')),
            ),
            NavigationRailDestination(
              icon: Badge.count(count: unread, isLabelVisible: unread > 0, child: const ChatGlyph()),
              selectedIcon: Badge.count(count: unread, isLabelVisible: unread > 0, child: const ChatGlyph(filled: true)),
              label: Text(context.tr('Chat')),
            ),
          ],
        )),
      ),
    );
  }
}
