import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_sidebar_theme.dart';
import '../../../core/utils/home_formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/churches_provider.dart';
import '../../providers/member_session_provider.dart';

/// Sidebar header displaying the IUMEC logo and current user/member identity.
class AppSidebarHeader extends StatelessWidget {
  final VoidCallback? onClose;

  const AppSidebarHeader({super.key, this.onClose});

  @override
  Widget build(BuildContext context) {
    final sidebarTheme = AppSidebarTheme.of(context);
    final member = context.watch<MemberSessionProvider>().profile;
    final user = context.watch<AuthProvider>().user;
    final churches = context.watch<ChurchesProvider>().churches;
    final title = member?.fullName ?? user?.name ?? AppConstants.appName;
    final subtitle = member != null
        ? 'C.C. ${member.documentNumber} • ${resolveMemberChurchName(member.churchId, churches)}'
        : user != null
        ? context.tr('Administrador / Pastor')
        : context.tr('Iglesia Unión Misionera Evangélica Colombia');

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
      decoration: BoxDecoration(
        color: sidebarTheme.headerBackground,
        border: Border(bottom: BorderSide(color: sidebarTheme.divider)),
      ),
      child: Row(
        children: [
          const ClipOval(
            child: SizedBox(
              width: 40,
              height: 40,
              child: Image(
                image: AssetImage('assets/logo.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: sidebarTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: sidebarTheme.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          if (onClose != null)
            IconButton(
              onPressed: onClose,
              tooltip: context.tr('Cerrar menú'),
              icon: Icon(Icons.close, color: sidebarTheme.textSecondary),
            ),
        ],
      ),
    );
  }
}
