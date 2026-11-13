import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../providers/auth_provider.dart';
import '../../providers/churches_provider.dart';
import '../../providers/statistics_provider.dart';
import '../statistics/admin_statistics_dashboard.dart';
import 'home_section_header.dart';

import '../../../core/l10n/app_strings.dart';
class HomeAdminMetricsSection extends StatelessWidget {
  final bool showMetrics;
  const HomeAdminMetricsSection({super.key, required this.showMetrics});

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = context.watch<AuthProvider>().isAuthenticated;
    if (!isAuthenticated || !showMetrics) return const SizedBox.shrink();
    final stats = context.watch<StatisticsProvider>();
    final churches = context.watch<ChurchesProvider>().churches;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: context.tr('Panel Administrativo'),
          onAction: stats.load,
          actionLabel: context.tr('Actualizar'),
        ),
        AdminStatisticsDashboard(stats: stats, churches: churches),
        const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
      ],
    );
  }
}
