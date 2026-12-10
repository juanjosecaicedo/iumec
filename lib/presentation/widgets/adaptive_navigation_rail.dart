import 'package:material_ui/material_ui.dart';
import '../../core/l10n/app_strings.dart';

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

  int? get _selectedIndex =>
      (currentIndex >= 0 && currentIndex <= 4) ? currentIndex : null;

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
          selectedIndex: _selectedIndex,
          onDestinationSelected: onTap,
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
              icon: const Icon(Icons.event_available_outlined),
              selectedIcon: const Icon(Icons.event_available),
              label: Text(context.tr('Asistencia')),
            ),
          ],
        ),
      ),
    );
  }
}
