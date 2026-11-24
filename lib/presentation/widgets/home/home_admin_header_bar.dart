import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/statistics_provider.dart';
import '../statistics/statistics_formatters.dart';
import '../../../design_system.dart';

class HomeAdminHeaderBar extends StatelessWidget {
  final bool showMetrics;
  final VoidCallback onToggleMetrics;

  const HomeAdminHeaderBar({
    super.key,
    required this.showMetrics,
    required this.onToggleMetrics,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated) return const SizedBox.shrink();
    final sys = context.watch<StatisticsProvider>().systemStatistics;
    final subtitle = sys != null
        ? '${StatisticsFormatters.formatInt(sys.members.totalMembers)} ${context.tr('miembros')} • ${StatisticsFormatters.formatInt(sys.eventAttendance.activeMembers)} ${context.tr('activos')}'
        : context.tr('Pastores & Líderes IUMEC');

    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 4,
            backgroundColor: LuminaFaithDesignSystem.primaryContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('Sesión Administrativa')}: ${auth.user?.name ?? context.tr('Pastores & Líderes')}',
                  style: TextStyle(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: cs.outline),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: onToggleMetrics,
            icon: Icon(
              showMetrics
                  ? Icons.visibility_off_outlined
                  : Icons.insights_outlined,
              size: 13,
            ),
            label: Text(
              context.tr(showMetrics ? 'Ocultar' : 'Métricas'),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
