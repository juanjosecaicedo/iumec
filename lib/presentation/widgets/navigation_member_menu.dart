import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../../domain/entities/member_profile.dart';
import '../providers/member_session_provider.dart';

/// Member session dropdown chip shown in [NavigationUserMenu].
class NavigationMemberMenu extends StatelessWidget {
  final MemberProfile member;
  final String initials;

  const NavigationMemberMenu({
    super.key,
    required this.member,
    required this.initials,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopupMenuButton<String>(
      tooltip: context.tr('Sesión de Miembro'),
      onSelected: (v) {
        if (v == 'clear_member') context.read<MemberSessionProvider>().clearSession();
      },
      itemBuilder: (ctx) => [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(member.fullName, style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
              Text('Doc: ${member.documentNumber}', style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'clear_member',
          child: Row(
            children: [
              const Icon(Icons.exit_to_app, size: 18, color: LuminaFaithDesignSystem.error),
              const SizedBox(width: 8),
              Text(ctx.tr('Cambiar documento')),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: LuminaFaithDesignSystem.primaryContainer.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: LuminaFaithDesignSystem.primaryContainer.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: LuminaFaithDesignSystem.primary,
              child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 80),
              child: Text(
                member.firstName,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            Icon(Icons.arrow_drop_down, size: 16, color: theme.colorScheme.primary),
          ],
        ),
      ),
    );
  }
}
