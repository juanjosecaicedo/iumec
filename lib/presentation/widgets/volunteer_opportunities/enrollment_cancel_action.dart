import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../../domain/entities/volunteer_enrollment.dart';
import '../../providers/my_volunteer_enrollments_provider.dart';

import '../../../core/l10n/app_strings.dart';
Future<void> cancelVolunteerEnrollment(
  BuildContext context, {
  required VolunteerEnrollment enrollment,
  required int memberId,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(context.tr('Cancelar vinculación')),
      content: Text(
        context.tr(
          '¿Estás seguro de que deseas cancelar esta vinculación? Esta acción no se puede deshacer.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.tr('No, mantener')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          child: Text(context.tr('Sí, cancelar')),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  final provider = context.read<MyVolunteerEnrollmentsProvider>();
  final success = await provider.cancel(id: enrollment.id, memberId: memberId);
  if (!context.mounted) return;
  if (success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('Vinculación cancelada exitosamente.'))),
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
