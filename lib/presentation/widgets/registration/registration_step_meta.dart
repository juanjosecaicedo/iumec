import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';

/// Number of form steps in the registration onboarding (welcome and
/// success screens are not counted).
const int registrationStepCount = 7;

/// Copy shown at the top of each onboarding step.
class RegistrationStepMeta {
  final String kicker;
  final String title;
  final String subtitle;

  const RegistrationStepMeta(this.kicker, this.title, this.subtitle);
}

List<RegistrationStepMeta> registrationStepMetas(BuildContext context) => [
  RegistrationStepMeta(
    context.tr('DATOS PERSONALES'),
    context.tr('¿Cómo te llamas?'),
    context.tr('Escríbelo tal como aparece en tu documento.'),
  ),
  RegistrationStepMeta(
    context.tr('DATOS PERSONALES'),
    context.tr('Tu identificación'),
    context.tr('La usamos para que no se duplique tu registro.'),
  ),
  RegistrationStepMeta(
    context.tr('DATOS PERSONALES'),
    context.tr('Cuéntanos sobre ti'),
    context.tr('Nos ayuda a invitarte a los grupos adecuados.'),
  ),
  RegistrationStepMeta(
    context.tr('CONTACTO'),
    context.tr('¿Cómo te contactamos?'),
    context.tr('Te escribiremos solo para temas de tu iglesia.'),
  ),
  RegistrationStepMeta(
    context.tr('TU IGLESIA'),
    context.tr('Elige tu sede'),
    context.tr('Es la iglesia local donde te congregas.'),
  ),
  RegistrationStepMeta(
    context.tr('TU CAMINAR DE FE'),
    context.tr('Tu caminar con Dios'),
    context.tr(
      'No hay respuestas incorrectas: queremos acompañarte desde donde estás.',
    ),
  ),
  RegistrationStepMeta(
    context.tr('CASI LISTO'),
    context.tr('Tus dones y talentos'),
    context.tr('Así sabremos dónde podrías servir. Puedes saltar este paso.'),
  ),
];
