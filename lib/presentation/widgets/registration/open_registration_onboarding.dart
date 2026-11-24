import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/di/injection.dart';
import '../../providers/registration_provider.dart';
import '../../screens/registration_screen.dart';

/// Full-screen route for the member registration onboarding, with its own
/// [RegistrationProvider] (a factory instance, disposed with the route).
Route<void> registrationOnboardingRoute() => MaterialPageRoute<void>(
  fullscreenDialog: true,
  builder: (_) => ChangeNotifierProvider(
    create: (_) => sl<RegistrationProvider>(),
    child: const RegistrationScreen(),
  ),
);

/// Opens the registration onboarding above the current navigation shell.
Future<void> openRegistrationOnboarding(BuildContext context) =>
    Navigator.of(context).push(registrationOnboardingRoute());
