import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../domain/entities/member_profile.dart';
import '../providers/member_session_provider.dart';
import '../screens/member_settings_shell_screen.dart';
import 'navigation_member_menu_chip.dart';
import 'navigation_member_menu_items.dart';
import 'navigation_tab_indices.dart';

/// Member session dropdown chip shown in [NavigationUserMenu].
class NavigationMemberMenu extends StatelessWidget {
  final MemberProfile member;
  final String initials;

  const NavigationMemberMenu({super.key, required this.member, required this.initials});

  void _onSelected(BuildContext context, String value) {
    if (value == 'profile') {
      NavigationShellScope.openOrPush(
        context,
        tabIndex: NavigationTabIndex.profile,
        fallback: (_) => const MemberSettingsShellScreen(),
      );
      return;
    }
    if (value == 'clear_member') {
      context.read<MemberSessionProvider>().clearSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      tooltip: context.tr('Sesión de Miembro'),
      offset: const Offset(0, 44),
      color: cs.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      constraints: const BoxConstraints(minWidth: 264, maxWidth: 288),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant),
      ),
      onSelected: (v) => _onSelected(context, v),
      itemBuilder: (ctx) => [
        PopupMenuItem<String>(
          enabled: false,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: NavigationMemberMenuHeader(member: member),
        ),
        const PopupMenuDivider(height: 1),
        PopupMenuItem<String>(
          value: 'profile',
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: NavigationMemberMenuActionTile(
            icon: LucideIcons.user,
            title: ctx.tr('Mi Perfil'),
            subtitle: ctx.tr('Datos personales y ajustes'),
            showChevron: true,
          ),
        ),
        PopupMenuItem<String>(
          value: 'clear_member',
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: NavigationMemberMenuActionTile(
            icon: LucideIcons.logOut,
            title: ctx.tr('Cambiar documento'),
            subtitle: ctx.tr('Cerrar sesión de miembro'),
            destructive: true,
          ),
        ),
      ],
      child: NavigationMemberMenuChip(
        initials: initials,
        firstName: member.firstName,
        fullName: member.fullName,
        avatarUrl: member.avatarUrl,
        avatarColor: member.avatarColor,
      ),
    );
  }
}
