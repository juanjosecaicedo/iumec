import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/member_contact_field.dart';

/// The words of the contact change sheet for email or phone.
class MemberContactChangeTexts {
  final BuildContext context;
  final MemberContactField field;
  const MemberContactChangeTexts(this.context, this.field);

  bool get _email => field == MemberContactField.email;

  String get title =>
      context.tr(_email ? 'Cambiar correo' : 'Cambiar teléfono');

  String get valueLabel =>
      context.tr(_email ? 'Nuevo correo electrónico' : 'Nuevo teléfono');

  TextInputType get keyboardType =>
      _email ? TextInputType.emailAddress : TextInputType.phone;

  String get valueMessage => context.tr(_email
      ? 'Te enviaremos un código a tu nuevo correo para confirmar que es tuyo.'
      : 'Te enviaremos un código a tu correo registrado para confirmar el cambio.');

  String get codeMessage => context.tr(_email
      ? 'Escribe el código que enviamos a tu nuevo correo.'
      : 'Escribe el código que enviamos a tu correo registrado.');
}
