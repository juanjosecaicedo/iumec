import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import 'registration_summary_card.dart';

/// Final onboarding screen shown after a successful registration.
class RegistrationSuccessView extends StatelessWidget {
  final String firstName;
  final String churchName;
  final String statusLabel;
  final String email;
  final VoidCallback onHome;
  final VoidCallback onRegisterAnother;

  const RegistrationSuccessView({
    super.key,
    required this.firstName,
    required this.churchName,
    required this.statusLabel,
    required this.email,
    required this.onHome,
    required this.onRegisterAnother,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final message =
        '$firstName, ${context.tr('tu registro en')} $churchName ${context.tr('quedó listo. Un pastor de tu sede se pondrá en contacto contigo.')}';

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 48, 28, 24),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: cs.primaryContainer,
                  child: Icon(Icons.check_rounded, size: 48, color: cs.primary),
                ),
                const SizedBox(height: 28),
                Text(
                  context.tr('¡Ya eres parte de la familia!'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, height: 1.5, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 28),
                RegistrationSummaryCard(
                  rows: [
                    (context.tr('Sede'), churchName),
                    (context.tr('Estado'), statusLabel),
                    (context.tr('Correo'), email),
                  ],
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton(onPressed: onHome, child: Text(context.tr('Ir al inicio'))),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: onRegisterAnother,
                child: Text(context.tr('Registrar a otra persona')),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
