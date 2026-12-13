import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'member_option_dropdown.dart';
import 'member_profile_form_controller.dart';
import 'member_profile_section_card.dart';
import 'member_two_fields.dart';

/// "Contacto de emergencia": who to call, their phone and relationship.
class MemberEmergencyFields extends StatelessWidget {
  final MemberProfileFormController form;
  final VoidCallback onChanged;

  const MemberEmergencyFields({
    super.key,
    required this.form,
    required this.onChanged,
  });

  static const relationships = {
    'spouse': 'Cónyuge',
    'parent': 'Padre o madre',
    'child': 'Hijo/a',
    'sibling': 'Hermano/a',
    'relative': 'Otro familiar',
    'friend': 'Amigo/a',
    'other': 'Otro',
  };

  @override
  Widget build(BuildContext context) {
    return MemberProfileSectionCard(
      title: context.tr('Contacto de emergencia'),
      children: [
        TextField(
          key: const ValueKey('profile_emergency_name'),
          controller: form.emergencyCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: context.tr('Nombre'),
            hintText: context.tr('¿A quién llamamos?'),
          ),
        ),
        MemberTwoFields(
          first: TextField(
            key: const ValueKey('profile_emergency_phone'),
            controller: form.emergencyPhoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: context.tr('Teléfono')),
          ),
          second: MemberOptionDropdown(
            id: 'profile_emergency_relationship',
            label: context.tr('Parentesco'),
            options: relationships,
            value: form.emergencyRelationship,
            onChanged: (v) {
              form.emergencyRelationship = v;
              onChanged();
            },
          ),
        ),
      ],
    );
  }
}
