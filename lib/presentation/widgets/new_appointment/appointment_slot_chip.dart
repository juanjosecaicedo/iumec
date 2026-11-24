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
        : Theme.of(context).colorScheme.surface;
    final border = isBooked
        ? Theme.of(context).colorScheme.outlineVariant
        : Theme.of(context).colorScheme.outline;
    final fg = isBooked
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : Theme.of(context).colorScheme.onSurface;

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
