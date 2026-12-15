import 'package:material_ui/material_ui.dart';
import 'appointment_labels.dart';

/// Month and day in a small tile; [inverse] for the dark highlight.
class AppointmentDateBlock extends StatelessWidget {
  final DateTime date;
  final bool inverse;
  final double width;

  const AppointmentDateBlock({super.key, required this.date, this.inverse = false, this.width = 52});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = inverse ? cs.inverseSurface : cs.surfaceContainer;
    final ink = inverse ? cs.onInverseSurface : cs.onSurface;
    final d = date.toLocal();
    return Container(
      width: width,
      height: width + 4,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(
          AppointmentLabels.month(context, d),
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ink.withValues(alpha: 0.72)),
        ),
        Text('${d.day}', style: TextStyle(fontSize: width * 0.4, height: 1.15, fontWeight: FontWeight.w700, color: ink)),
      ]),
    );
  }
}
