import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

class FloatingDateBadge extends StatelessWidget {
  final String month;
  final String day;
  final double size;

  const FloatingDateBadge({
    super.key,
    required this.month,
    required this.day,
    this.size = 46.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            month.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: LuminaFaithDesignSystem.primary,
              letterSpacing: 0.5,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            day,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Theme.of(context).colorScheme.onSurface,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
