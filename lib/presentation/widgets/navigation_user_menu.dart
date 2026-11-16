import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../providers/auth_provider.dart';
import '../providers/member_session_provider.dart';
import '../screens/login_screen.dart';
import 'navigation_member_menu.dart';

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts[0][0].toUpperCase();
  return (parts[0][0] + parts[1][0]).toUpperCase();
}

/// Right-hand user/member session selector in [NavigationAppBar].
class NavigationUserMenu extends StatelessWidget {
  const NavigationUserMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final member = context.watch<MemberSessionProvider>().profile;
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);

    if (user != null) {
      return PopupMenuButton<String>(
        tooltip: context.tr('Cuenta Administrador'),
        onSelected: (v) { if (v == 'logout') context.read<AuthProvider>().logout(); },
        itemBuilder: (ctx) => [
          PopupMenuItem(
            enabled: false,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user.name, style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
              Text(ctx.tr('Administrador / Pastor'), style: const TextStyle(fontSize: 11, color: LuminaFaithDesignSystem.primary)),
            ]),
          ),
          const PopupMenuDivider(),
          PopupMenuItem(
            value: 'logout',
            child: Row(children: [
              const Icon(Icons.logout, size: 18, color: LuminaFaithDesignSystem.error),
              const SizedBox(width: 8),
              Text(ctx.tr('Cerrar sesión')),
            ]),
          ),
        ],
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          CircleAvatar(radius: 14, backgroundColor: LuminaFaithDesignSystem.primaryContainer, child: Text(_initials(user.name), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
          const SizedBox(width: 8),
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 100), child: Text(user.name, style: theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurface, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis, maxLines: 1)),
          Icon(Icons.arrow_drop_down, size: 18, color: theme.colorScheme.onSurfaceVariant),
        ]),
      );
    }

    if (member != null) {
      return NavigationMemberMenu(member: member, initials: _initials(member.fullName));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen())),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerLow, borderRadius: BorderRadius.circular(20), border: Border.all(color: theme.colorScheme.outlineVariant)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.person_outline, size: 15, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 5),
            Text(strings.signIn, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface)),
          ]),
        ),
      ),
    );
  }
}
