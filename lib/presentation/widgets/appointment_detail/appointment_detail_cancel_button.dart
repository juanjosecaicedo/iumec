import 'package:material_ui/material_ui.dart';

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
          foregroundColor: Theme.of(context).colorScheme.error,
          side: BorderSide(
            color: Theme.of(context).colorScheme.error,
            width: 1.5,
          ),
          minimumSize: const Size.fromHeight(48),
        ),
        onPressed: isCancelling ? null : onCancel,
        icon: isCancelling
            ? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Theme.of(context).colorScheme.error,
                ),
              )
            : const Icon(Icons.cancel_outlined),
        label: Text(isCancelling ? 'Cancelando...' : 'Cancelar cita'),
      ),
    );
  }
}
