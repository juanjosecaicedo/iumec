import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'onboarding_motion.dart';

/// Step 5: switches for notifications and location. Nothing is asked to the
/// system here; the onboarding asks when it finishes, only for what is on.
class OnboardingPermissionsArt extends StatelessWidget {
  final bool notifications;
  final bool location;
  final ValueChanged<bool> onNotifications;
  final ValueChanged<bool> onLocation;

  const OnboardingPermissionsArt({
    super.key,
    required this.notifications,
    required this.location,
    required this.onNotifications,
    required this.onLocation,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusLg + 2);

    Widget item(IconData icon, String title, String desc, bool value, ValueChanged<bool> onChanged, int delay) => Appear(
          delay: Duration(milliseconds: delay),
          child: Material(
            color: cs.surface,
            shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: cs.outlineVariant)),
            child: SwitchListTile(
              value: value,
              onChanged: onChanged,
              shape: RoundedRectangleBorder(borderRadius: radius),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              secondary: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: cs.onSurface),
              ),
              title: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
              subtitle: Text(desc, style: TextStyle(fontSize: 13, height: 1.35, color: cs.onSurfaceVariant)),
            ),
          ),
        );

    return SizedBox(
      width: 360,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        item(Icons.notifications_none, context.tr('Notificaciones'),
            context.tr('Versículo del día, retos y recordatorios de tus citas.'), notifications, onNotifications, 0),
        const SizedBox(height: 12),
        item(Icons.location_on_outlined, context.tr('Ubicación'),
            context.tr('Para registrar tu asistencia al llegar y mostrarte la sede más cercana.'), location, onLocation, 120),
      ]),
    );
  }
}
