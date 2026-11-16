import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import 'navigation_user_menu.dart';

/// Top application bar for [NavigationShell] with hamburger menu trigger,
/// IUMEC brand identity, and user/member session selector.
class NavigationAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onOpenMenu;
  final FocusNode menuFocusNode;

  const NavigationAppBar({
    super.key,
    required this.onOpenMenu,
    required this.menuFocusNode,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final menuLabel = context.tr('Abrir menú');

    return AppBar(
      backgroundColor: theme.colorScheme.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 0,
      leading: Semantics(
        label: menuLabel,
        button: true,
        child: IconButton(
          focusNode: menuFocusNode,
          icon: Icon(Icons.menu, color: theme.colorScheme.onSurfaceVariant),
          tooltip: menuLabel,
          onPressed: onOpenMenu,
        ),
      ),
      title: Row(
        children: [
          const ClipOval(
            child: SizedBox(
              width: 30,
              height: 30,
              child: Image(
                image: AssetImage('assets/logo.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            AppConstants.appName,
            style: theme.textTheme.headlineSmall!.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
      actions: const [NavigationUserMenu(), SizedBox(width: 8)],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(color: theme.colorScheme.outlineVariant, height: 1.0),
      ),
    );
  }
}
