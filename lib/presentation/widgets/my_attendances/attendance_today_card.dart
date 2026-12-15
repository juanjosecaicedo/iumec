import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/auto_attendance_provider.dart';
import '../../providers/member_session_provider.dart';
import '../member_list/member_list_navigation.dart';
import 'attendance_today_status.dart';

/// The member's church and what happens today: the next service and whether
/// it will be registered on arrival, plus manual registration.
class AttendanceTodayCard extends StatelessWidget {
  final int memberId;
  const AttendanceTodayCard({super.key, required this.memberId});

  @override
  Widget build(BuildContext context) {
    final auto = context.watch<AutoAttendanceProvider>();
    final profile = context.watch<MemberSessionProvider>().profile;
    final ctx = auto.contextData;
    final cs = Theme.of(context).colorScheme;
    final name = ctx?.church?.name ?? profile?.churchName ?? context.tr('Mi Iglesia');
    final address = ctx?.church?.address ?? profile?.churchAddress;
    final status = AttendanceTodayStatus.of(context, auto);
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusLg);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cs.surface, borderRadius: radius, border: Border.all(color: cs.outlineVariant)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.church_outlined, size: 20, color: cs.onSurface),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
              if (address != null && address.isNotEmpty)
                Text(address, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ),
          if (ctx?.enabled ?? false)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(12)),
              child: Text(
                'Auto · ${ctx!.radiusMeters} m',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.primary),
              ),
            ),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(12)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(status.icon, size: 20, color: status.done ? cs.primary : cs.onSurface),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(status.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
                const SizedBox(height: 2),
                Text(status.subtitle, style: TextStyle(fontSize: 12.5, height: 1.35, color: cs.onSurfaceVariant)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => openNewAttendanceScreen(context, memberId: memberId),
              icon: const Icon(Icons.add, size: 18),
              label: Text(context.tr('Registrar asistencia')),
            ),
          ),
          if (ctx?.enabled ?? false) ...[
            const SizedBox(width: 8),
            IconButton.outlined(
              tooltip: context.tr('Verificar ubicación ahora'),
              onPressed: auto.refreshContextAndEvaluate,
              icon: const Icon(Icons.refresh, size: 20),
            ),
          ],
        ]),
      ]),
    );
  }
}
