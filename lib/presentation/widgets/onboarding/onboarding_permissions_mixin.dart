import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/services/device_location_service.dart';
import '../../../core/services/push_notification_service.dart';

/// The onboarding's notification and location switches. Turning one on asks
/// the system right away; if the person says no, the switch goes back off and
/// a message offers the phone's settings.
mixin OnboardingPermissionsMixin<T extends StatefulWidget> on State<T> {
  bool notificationsOn = true;
  bool locationOn = false;

  /// Whether the notification prompt was already shown from the switch.
  bool notificationsAsked = false;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    _readLocation();
  }

  Future<void> _readLocation() async {
    if (!sl.isRegistered<DeviceLocationService>()) return;
    final allowed = await sl<DeviceLocationService>().isAllowed();
    if (mounted && allowed) setState(() => locationOn = true);
  }

  Future<void> toggleNotifications(bool on) async {
    if (_asking) return;
    setState(() => notificationsOn = on);
    if (!on) return;
    _asking = true;
    notificationsAsked = true;
    final push = sl<PushNotificationService>()..deferPermission = false;
    final allowed = await push.enableNotifications();
    _asking = false;
    if (!mounted || allowed) return;
    setState(() => notificationsOn = false);
    _tell('Las notificaciones están desactivadas para IUMEC. Actívalas en los ajustes del teléfono.',
        () => sl<DeviceLocationService>().openSettings());
  }

  Future<void> toggleLocation(bool on) async {
    if (_asking) return;
    setState(() => locationOn = on);
    if (!on) return;
    _asking = true;
    final location = sl<DeviceLocationService>();
    final access = await location.requestAccess();
    _asking = false;
    if (!mounted || access == LocationAccess.granted) return;
    if (access == LocationAccess.serviceOff) {
      // Allowed, but the phone's location is off: keep the switch on.
      _tell('Permiso concedido. Enciende la ubicación del teléfono para usarla.',
          () => location.openSettings(locationService: true));
      return;
    }
    setState(() => locationOn = false);
    _tell(
      access == LocationAccess.deniedForever
          ? 'La ubicación está bloqueada para IUMEC. Actívala en los ajustes del teléfono.'
          : 'No se concedió el permiso de ubicación.',
      access == LocationAccess.deniedForever ? location.openSettings : null,
    );
  }

  void _tell(String message, VoidCallback? openSettings) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(context.tr(message)),
        action: openSettings == null
            ? null
            : SnackBarAction(label: context.tr('Abrir ajustes'), onPressed: openSettings),
      ));
  }
}
