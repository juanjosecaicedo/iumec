import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'onboarding_motion.dart';
import 'onboarding_pulse_rings.dart';

/// Step 3: a pin drops on a small map, pulses, and a "registered" toast
/// slides up.
class OnboardingAttendanceArt extends StatelessWidget {
  const OnboardingAttendanceArt({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget road({double? top, double? left, double? width, double? height}) => Positioned(
          top: top,
          left: left,
          right: width == null ? 0 : null,
          bottom: height == null ? 0 : null,
          width: width,
          height: height,
          child: ColoredBox(color: cs.surface),
        );

    return SizedBox(
      width: 340,
      height: 340,
      child: Stack(alignment: Alignment.center, children: [
        Appear(
          child: Container(
            width: 300,
            height: 280,
            decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: Stack(children: [
              road(top: 90, left: 0, height: 14),
              road(top: 0, left: 120, width: 12),
              road(top: 200, left: 0, height: 10),
              Positioned(
                left: 96,
                top: 96,
                child: OnboardingPulseRings(
                  size: 56,
                  child: Appear(
                    delay: const Duration(milliseconds: 200),
                    rise: -60,
                    child: Icon(Icons.location_on, size: 52, color: cs.primary),
                  ),
                ),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 10,
          right: 10,
          bottom: 14,
          child: Appear(
            delay: const Duration(milliseconds: 1200),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: cs.inverseSurface, borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                CircleAvatar(radius: 14, backgroundColor: cs.primary, child: Icon(Icons.check, size: 16, color: cs.onPrimary)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr('Asistencia registrada · Culto 6:00 PM'),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onInverseSurface),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
