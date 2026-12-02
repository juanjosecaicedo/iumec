import 'package:material_ui/material_ui.dart';

class UnavailabilityDay extends StatelessWidget {
  final DateTime day;
  final bool unavailable;
  final bool service;
  const UnavailabilityDay(
    this.day,
    this.unavailable,
    this.service, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final today = DateUtils.isSameDay(day, DateTime.now());
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: unavailable ? cs.surfaceContainer : null,
        border: today ? Border.all(color: cs.onSurface, width: 1.5) : null,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            '${day.day}',
            style: TextStyle(
              color: unavailable ? cs.onSurfaceVariant : cs.onSurface,
              fontWeight: today ? FontWeight.w600 : FontWeight.w400,
              decoration: unavailable ? TextDecoration.lineThrough : null,
            ),
          ),
          if (service)
            Positioned(
              bottom: 3,
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: cs.onSurface,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
