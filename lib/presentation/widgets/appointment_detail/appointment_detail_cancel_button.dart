import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

class AppointmentDetailCancelButton extends StatelessWidget {
  final bool isCancelling;
  final VoidCallback onCancel;

  const AppointmentDetailCancelButton({
    super.key,
    required this.isCancelling,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: LuminaFaithDesignSystem.error,
          side: const BorderSide(
            color: LuminaFaithDesignSystem.error,
            width: 1.5,
          ),
          minimumSize: const Size.fromHeight(48),
        ),
        onPressed: isCancelling ? null : onCancel,
        icon: isCancelling
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: LuminaFaithDesignSystem.error,
                ),
              )
            : const Icon(Icons.cancel_outlined),
        label: Text(isCancelling ? 'Cancelando...' : 'Cancelar cita'),
      ),
    );
  }
}
