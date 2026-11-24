import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../../domain/entities/volunteer_enrollment.dart';
import '../../../domain/entities/volunteering_config.dart';
import '../../providers/volunteering_config_provider.dart';

class EnrollmentCancelSection extends StatelessWidget {
  final VolunteerEnrollment enrollment;
  final bool cancelling;
  final VoidCallback onCancel;

  const EnrollmentCancelSection({
    super.key,
    required this.enrollment,
    required this.cancelling,
    required this.onCancel,
  });

  ({bool allowed, String? reason}) _cancelWindow(VolunteeringConfig config) {
    final start = enrollment.opportunity?.startDate;
    if (start == null) return (allowed: true, reason: null);
    final deadline = start.subtract(
      Duration(hours: config.withdrawalNoticeHours),
    );
    if (DateTime.now().isBefore(deadline)) {
      return (allowed: true, reason: null);
    }
    return (
      allowed: false,
      reason:
          'Ya no puedes cancelar, faltan menos de '
          '${config.withdrawalNoticeHours}h para el inicio.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<VolunteeringConfigProvider>().config;
    if (config == null || !config.allowSelfWithdrawal) {
      return const SizedBox.shrink();
    }
    final window = _cancelWindow(config);
    if (!window.allowed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(
            LuminaFaithDesignSystem.radiusDefault,
          ),
        ),
        child: Text(
          window.reason ?? '',
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.error,
          side: BorderSide(
            color: Theme.of(context).colorScheme.error,
            width: 1.5,
          ),
        ),
        onPressed: cancelling ? null : onCancel,
        child: Text(cancelling ? 'Cancelando...' : 'Cancelar'),
      ),
    );
  }
}
