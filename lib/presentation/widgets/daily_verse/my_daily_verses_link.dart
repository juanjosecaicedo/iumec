import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/l10n/app_strings.dart';
import '../../screens/my_daily_verses/my_daily_verses_shell_screen.dart';
import '../navigation_tab_indices.dart';

/// Shortcut under the daily verse card to the member's own publications.
class MyDailyVersesLink extends StatelessWidget {
  const MyDailyVersesLink({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => NavigationShellScope.openOrPush(
        context,
        tabIndex: NavigationTabIndex.myDailyVerses,
        fallback: (_) => const MyDailyVersesShellScreen(),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: cs.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(LucideIcons.chartNoAxesColumn, size: 18, color: cs.onSurface),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.tr('Mis publicaciones y estadísticas'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
