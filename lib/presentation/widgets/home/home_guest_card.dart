import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/member_session_provider.dart';
import '../document_lookup/open_member_identification.dart';
import '../registration/open_registration_onboarding.dart';

/// Welcomes visitors and tells what they unlock by identifying.
class HomeGuestCard extends StatelessWidget {
  final MemberSessionProvider session;
  const HomeGuestCard({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('Bienvenidos a Casa'), style: LuminaFaithDesignSystem.titleText(20)),
          const SizedBox(height: 4),
          Text(
            context.tr('Identifícate para jugar el reto de hoy, la sopa bíblica y agendar citas.'),
            style: LuminaFaithDesignSystem.interText(15, height: 1.45, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () => openMemberIdentification(context, session),
                style: FilledButton.styleFrom(minimumSize: const Size(44, 44), shape: const StadiumBorder()),
                child: Text(context.tr('Entrar')),
              ),
              TextButton(
                onPressed: () => openRegistrationOnboarding(context),
                style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: cs.onSurface),
                child: Text(context.tr('Registrarme')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
