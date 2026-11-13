import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

class AppointmentSlotChip extends StatelessWidget {
  final String label;
  final bool isBooked;
  final VoidCallback? onTap;

  const AppointmentSlotChip({
    super.key,
    required this.label,
    required this.isBooked,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isBooked
        ? Theme.of(context).colorScheme.surfaceContainerHigh
        : LuminaFaithDesignSystem.primaryContainer.withValues(alpha: 0.1);
    final border = isBooked
        ? Theme.of(context).colorScheme.outlineVariant
        : LuminaFaithDesignSystem.primaryContainer.withValues(alpha: 0.4);
    final fg = isBooked
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : LuminaFaithDesignSystem.primary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(
            LuminaFaithDesignSystem.radiusDefault,
          ),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: fg,
          ),
        ),
      ),
    );
  }
}
