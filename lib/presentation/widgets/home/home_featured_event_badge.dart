import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

class HomeFeaturedEventBadge extends StatelessWidget {
  final String month;
  final String day;
  final String weekday;

  const HomeFeaturedEventBadge({
    super.key,
    required this.month,
    required this.day,
    required this.weekday,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 62,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFA5D6A7)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            month,
            style: Theme.of(context).textTheme.labelMedium!.copyWith(
              color: LuminaFaithDesignSystem.primary,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            day,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Color(0xFF191C1D),
              height: 1.1,
            ),
          ),
          Text(
            weekday,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
