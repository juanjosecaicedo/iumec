import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/my_event_registrations_provider.dart';

class CancelEventRegistrationButton extends StatelessWidget {
  final int registrationId;
  final String documentNumber;

  const CancelEventRegistrationButton({
    super.key,
    required this.registrationId,
    required this.documentNumber,
  });

  Future<void> _confirmAndCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('Cancelar inscripción')),
        content: Text(ctx.tr('¿Seguro que deseas cancelar esta inscripción?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.tr('No')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: LuminaFaithDesignSystem.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ctx.tr('Sí, cancelar')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final err = await context
        .read<MyEventRegistrationsProvider>()
        .cancelRegistration(
          registrationId: registrationId,
          documentNumber: documentNumber,
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? context.tr('Inscripción cancelada')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextButton.icon(
        onPressed: () => _confirmAndCancel(context),
        style: TextButton.styleFrom(
          foregroundColor: LuminaFaithDesignSystem.error,
        ),
        icon: const Icon(Icons.cancel_outlined, size: 18),
        label: Text(context.tr('Cancelar inscripción')),
      ),
    );
  }
}
