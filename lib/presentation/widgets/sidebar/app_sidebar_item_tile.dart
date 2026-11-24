import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_sidebar_theme.dart';
import '../../../design_system.dart';

/// Single vertical navigation item inside [AppSidebar] with >= 48px touch target.
class AppSidebarItemTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final bool isActive;
  final VoidCallback onTap;

  const AppSidebarItemTile({
    super.key,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sidebarTheme = AppSidebarTheme.of(context);
    final effectiveColor =
        isActive ? sidebarTheme.activeForeground : sidebarTheme.textPrimary;

    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        child: Material(
          color: isActive ? sidebarTheme.activeBackground : Colors.transparent,
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(
              LuminaFaithDesignSystem.radiusMd,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: effectiveColor.withValues(
                          alpha: sidebarTheme.iconBadgeAlpha,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: effectiveColor, size: 19),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isActive
                              ? sidebarTheme.activeForeground
                              : sidebarTheme.textPrimary,
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
