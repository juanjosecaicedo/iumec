import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

List<DropdownMenuItem<String>> registrationDocTypeItems(BuildContext context) => [
  DropdownMenuItem(value: 'national_id', child: Text(context.tr('Cédula de ciudadanía'))),
  DropdownMenuItem(value: 'identity_card', child: Text(context.tr('Tarjeta de identidad'))),
  DropdownMenuItem(value: 'passport', child: Text(context.tr('Pasaporte'))),
  DropdownMenuItem(value: 'foreign_id', child: Text(context.tr('Cédula de extranjería'))),
];

List<DropdownMenuItem<String>> registrationGenderItems(BuildContext context) => [
  DropdownMenuItem(value: 'male', child: Text(context.tr('Masculino'))),
  DropdownMenuItem(value: 'female', child: Text(context.tr('Femenino'))),
];

List<DropdownMenuItem<String>> registrationMaritalItems(BuildContext context) => [
  DropdownMenuItem(value: 'single', child: Text(context.tr('Soltero/a'))),
  DropdownMenuItem(value: 'married', child: Text(context.tr('Casado/a'))),
  DropdownMenuItem(value: 'divorced', child: Text(context.tr('Divorciado/a'))),
  DropdownMenuItem(value: 'widowed', child: Text(context.tr('Viudo/a'))),
  DropdownMenuItem(value: 'free_union', child: Text(context.tr('Unión libre'))),
  DropdownMenuItem(value: 'separated', child: Text(context.tr('Separado/a'))),
];

List<DropdownMenuItem<String>> registrationStatusItems(BuildContext context) => [
  DropdownMenuItem(value: 'active', child: Text(context.tr('Activo'))),
  DropdownMenuItem(value: 'inactive', child: Text(context.tr('Inactivo'))),
  DropdownMenuItem(value: 'transferred', child: Text(context.tr('Trasladado'))),
];
