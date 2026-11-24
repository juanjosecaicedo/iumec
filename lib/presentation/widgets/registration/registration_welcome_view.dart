import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import 'registration_benefit_tile.dart';
import 'registration_welcome_footer.dart';

/// First onboarding screen: logo, welcome message and benefits.
class RegistrationWelcomeView extends StatelessWidget {
  final VoidCallback onStart;
  final VoidCallback onClose;

  const RegistrationWelcomeView({
    super.key,
    required this.onStart,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: IconButton(
              tooltip: context.tr('Cerrar'),
              onPressed: onClose,
              icon: const Icon(Icons.close),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainer,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const CircleAvatar(
                    backgroundImage: AssetImage('assets/logo.png'),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  context.tr('Te damos la bienvenida a la familia IUMEC'),
                  style: tt.headlineLarge!.copyWith(
                    fontSize: 32,
                    height: 38 / 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr(
                    'En unos minutos quedarás registrado como miembro. Te pediremos solo lo necesario.',
                  ),
                  style: TextStyle(fontSize: 16, height: 1.5, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 32),
                RegistrationBenefitTile(
                  icon: Icons.favorite_border,
                  title: context.tr('Acompañamiento pastoral'),
                  description: context.tr('Tus pastores podrán conocerte y acompañarte.'),
                ),
                const SizedBox(height: 18),
                RegistrationBenefitTile(
                  icon: Icons.calendar_month_outlined,
                  title: context.tr('Invitaciones a eventos'),
                  description: context.tr('Entérate de cultos, retiros y actividades.'),
                ),
                const SizedBox(height: 18),
                RegistrationBenefitTile(
                  icon: Icons.home_work_outlined,
                  title: context.tr('Tu sede'),
                  description: context.tr('Quedarás vinculado a tu iglesia local.'),
                ),
              ],
            ),
          ),
        ),
        RegistrationWelcomeFooter(onStart: onStart),
      ],
    );
  }
}
