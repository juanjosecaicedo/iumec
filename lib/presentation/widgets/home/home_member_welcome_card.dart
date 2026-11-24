import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/home_formatters.dart';
import '../../../design_system.dart';
import '../../providers/churches_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/my_appointments_provider.dart';
import 'home_surface_card.dart';

class HomeMemberWelcomeCard extends StatelessWidget {
  final VoidCallback onOpenAppointments;
  const HomeMemberWelcomeCard({super.key, required this.onOpenAppointments});

  @override
  Widget build(BuildContext context) {
    final member = context.watch<MemberSessionProvider>().profile;
    if (member == null) return const SizedBox.shrink();
    final churches = context.watch<ChurchesProvider>().churches;
    final churchName = resolveMemberChurchName(member.churchId, churches);
    final apptCount = sl<MyAppointmentsProvider>().items.length;
    final apptLabel = apptCount > 0
        ? '${context.tr('Mis Citas')} ($apptCount) →'
        : '${context.tr('Mis Citas')} →';

    final cs = Theme.of(context).colorScheme;
    return HomeSurfaceCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: LuminaFaithDesignSystem.onPrimaryContainer,
            child: Text(
              memberInitials(member),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.fullName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: cs.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'C.C. ${member.documentNumber} • $churchName',
                  style: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onOpenAppointments,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                apptLabel,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: cs.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
