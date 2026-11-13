import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../../domain/entities/create_volunteer_enrollment_params.dart';
import '../../../domain/entities/volunteer_enrollment.dart';
import '../../providers/volunteer_opportunity_detail_provider.dart';

import '../../../core/l10n/app_strings.dart';
Future<void> enrollInOpportunity(
  BuildContext context, {
  required int memberId,
  required int opportunityId,
  required String notes,
  VoidCallback? onEnrolled,
}) async {
  final provider = context.read<VolunteerOpportunityDetailProvider>();
  final trimmed = notes.trim();
  final success = await provider.enroll(
    CreateVolunteerEnrollmentParams(
      memberId: memberId,
      volunteerOpportunityId: opportunityId,
      notes: trimmed.isEmpty ? null : trimmed,
    ),
  );
  if (!context.mounted) return;
  if (success) {
    onEnrolled?.call();
    final message = switch (provider.createdEnrollment?.status) {
      VolunteerEnrollmentStatus.approved =>
        '¡Listo! Te has vinculado exitosamente.',
      VolunteerEnrollmentStatus.pending =>
        'Solicitud enviada, pendiente de aprobación.',
      VolunteerEnrollmentStatus.waitlisted =>
        'Has sido añadido a la lista de espera.',
      _ => 'Vinculación registrada.',
    };
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.tr('Vinculación registrada')),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('Entendido')),
          ),
        ],
      ),
    );
  } else if (provider.error != null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(provider.error!),
        backgroundColor: LuminaFaithDesignSystem.error,
      ),
    );
  }
}
