/// Static option sets used by the registration onboarding. Labels are
/// Spanish source strings; widgets translate them with `context.tr`.
typedef RegistrationOption = ({String value, String label});

const List<RegistrationOption> registrationDocTypes = [
  (value: 'national_id', label: 'Cédula de ciudadanía'),
  (value: 'identity_card', label: 'Tarjeta de identidad'),
  (value: 'passport', label: 'Pasaporte'),
  (value: 'foreign_id', label: 'Cédula de extranjería'),
];

const List<RegistrationOption> registrationMaritalStatuses = [
  (value: 'single', label: 'Soltero/a'),
  (value: 'married', label: 'Casado/a'),
  (value: 'free_union', label: 'Unión libre'),
  (value: 'separated', label: 'Separado/a'),
  (value: 'divorced', label: 'Divorciado/a'),
  (value: 'widowed', label: 'Viudo/a'),
];

const List<RegistrationOption> registrationMemberStatuses = [
  (value: 'active', label: 'Activo'),
  (value: 'inactive', label: 'Inactivo'),
  (value: 'transferred', label: 'Trasladado'),
];

/// Returns the Spanish source label for [value] within [options].
String registrationOptionLabel(
  List<RegistrationOption> options,
  String? value,
) {
  for (final o in options) {
    if (o.value == value) return o.label;
  }
  return value ?? '';
}
