import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../../domain/entities/attendance.dart';
import '../providers/pending_attendance_provider.dart';
import '../widgets/gradient_header.dart';
import '../widgets/new_attendance/new_attendance_actions.dart';
import '../widgets/new_attendance/new_attendance_card.dart';

import '../../core/l10n/app_strings.dart';
class NewAttendanceScreen extends StatelessWidget {
  final int memberId;
  final VoidCallback? onCreated;

  const NewAttendanceScreen({
    super.key,
    required this.memberId,
    this.onCreated,
  });

  void _selectType(BuildContext context, AttendanceTargetType type) {
    context.read<PendingAttendanceProvider>().selectType(
      type,
      memberId: memberId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final provider = context.watch<PendingAttendanceProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GradientHeader(
                title: context.tr('Registrar asistencia'),
                subtitle: context.tr('Elige si vas a registrar un evento o un servicio.'),
                showBackButton: true,
              ),
              Transform.translate(
                offset: const Offset(0, -28),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: margin),
                  child: NewAttendanceCard(
                    provider: provider,
                    onSelectType: (t) => _selectType(context, t),
                    onRetry: () => _selectType(context, provider.type!),
                    onSelectEvent: (e) => registerPendingEvent(
                      context,
                      memberId: memberId,
                      event: e,
                      onCreated: onCreated,
                    ),
                    onSelectService: (s) => registerPendingService(
                      context,
                      memberId: memberId,
                      service: s,
                      onCreated: onCreated,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
