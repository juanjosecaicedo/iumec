import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

class AppointmentDetailRescheduleButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onReschedule;

  const AppointmentDetailRescheduleButton({
    super.key,
    required this.isLoading,
    required this.onReschedule,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : onReschedule,
        style: OutlinedButton.styleFrom(
          foregroundColor: LuminaFaithDesignSystem.primary,
          side: const BorderSide(color: LuminaFaithDesignSystem.primary),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.edit_calendar_outlined, size: 18),
        label: Text(
          context.tr('Reprogramar cita'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
