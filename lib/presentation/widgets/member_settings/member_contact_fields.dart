import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

class MemberContactFields extends StatelessWidget {
  final TextEditingController emailCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController addressCtrl;
  final TextEditingController emergencyCtrl;
  final TextEditingController emergencyPhoneCtrl;
  final TextEditingController emergencyRelationshipCtrl;

  const MemberContactFields({
    super.key,
    required this.emailCtrl,
    required this.phoneCtrl,
    required this.addressCtrl,
    required this.emergencyCtrl,
    required this.emergencyPhoneCtrl,
    required this.emergencyRelationshipCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(
          const ValueKey('profile_email'),
          emailCtrl,
          context.tr('Correo electrónico'),
          TextInputType.emailAddress,
          lockedNote: context.tr(
            'Para cambiar tu correo o teléfono, contacta a un administrador.',
          ),
        ),
        const SizedBox(height: 12),
        _field(
          const ValueKey('profile_phone'),
          phoneCtrl,
          context.tr('Teléfono'),
          TextInputType.phone,
          lockedNote: context.tr(
            'Para cambiar tu correo o teléfono, contacta a un administrador.',
          ),
        ),
        const SizedBox(height: 12),
        _field(
          const ValueKey('profile_address'),
          addressCtrl,
          context.tr('Dirección'),
          TextInputType.streetAddress,
        ),
        const SizedBox(height: 12),
        _field(
          const ValueKey('profile_emergency_name'),
          emergencyCtrl,
          context.tr('Contacto de emergencia'),
          TextInputType.text,
        ),
        const SizedBox(height: 12),
        _field(
          const ValueKey('profile_emergency_phone'),
          emergencyPhoneCtrl,
          context.tr('Teléfono de emergencia'),
          TextInputType.phone,
        ),
        const SizedBox(height: 12),
        _field(
          const ValueKey('profile_emergency_relationship'),
          emergencyRelationshipCtrl,
          context.tr('Parentesco de emergencia'),
          TextInputType.text,
        ),
      ],
    );
  }

  Widget _field(
    Key key,
    TextEditingController c,
    String label,
    TextInputType type, {
    String? lockedNote,
  }) {
    return TextField(
      key: key,
      controller: c,
      keyboardType: type,
      readOnly: lockedNote != null,
      decoration: InputDecoration(
        labelText: label,
        helperText: lockedNote,
        helperMaxLines: 2,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
