import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/statistics_provider.dart';
import '../statistics/statistics_formatters.dart';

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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(radius: 4, backgroundColor: Color(0xFF10B981)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('Sesión Administrativa')}: ${auth.user?.name ?? context.tr('Pastores & Líderes')}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF34D399),
              side: const BorderSide(color: Color(0xFF059669)),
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
