import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/auto_attendance_provider.dart';
import '../providers/member_session_provider.dart';

class AutoAttendanceStatusBanner extends StatelessWidget {
  const AutoAttendanceStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final auto = context.watch<AutoAttendanceProvider>();
    final profile = context.watch<MemberSessionProvider>().profile;
    final ctx = auto.contextData;
    final churchName = ctx?.church?.name ?? profile?.churchName;
    final churchAddress = ctx?.church?.address ?? profile?.churchAddress;
    if (churchName == null && ctx == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isEnabled = ctx?.enabled ?? false;
    final isCheckedIn = auto.status == AutoAttendanceMonitorStatus.checkedIn;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.church_outlined, size: 18, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  churchName ?? context.tr('Mi Iglesia'),
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (isEnabled)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    'Auto (${ctx!.radiusMeters}m)',
                    style: theme.textTheme.labelSmall?.copyWith(color: cs.onPrimaryContainer, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          if (churchAddress != null && churchAddress.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(churchAddress, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
          ],
          if (isEnabled) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _statusText(context, auto, ctx?.pendingServicesToday.length ?? 0, ctx?.pendingEventsToday.length ?? 0),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isCheckedIn ? cs.primary : cs.onSurfaceVariant,
                      fontWeight: isCheckedIn ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: context.tr('Verificar ubicación ahora'),
                  onPressed: auto.refreshContextAndEvaluate,
                  icon: Icon(Icons.refresh, size: 18, color: cs.primary),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _statusText(BuildContext context, AutoAttendanceProvider auto, int servicesCount, int eventsCount) {
    if (auto.status == AutoAttendanceMonitorStatus.permissionDenied) {
      return context.tr('Activa el permiso de ubicación para asistencia automática.');
    }
    if (auto.status == AutoAttendanceMonitorStatus.checkedIn && auto.autoRegisteredToday.isNotEmpty) {
      return '${context.tr('Asistencia automática registrada')}: ${auto.autoRegisteredToday.first.title}';
    }
    if (servicesCount == 0 && eventsCount == 0) {
      return context.tr('Sin servicios o eventos pendientes por registrar hoy.');
    }
    final dist = auto.lastDistanceMeters != null ? ' • ${auto.lastDistanceMeters!.round()}m' : '';
    return '${context.tr('Hoy')}: $servicesCount ${context.tr('Servicios').toLowerCase()}, $eventsCount ${context.tr('Eventos').toLowerCase()}$dist';
  }
}
