import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'member_date_field.dart';
import 'member_option_dropdown.dart';
import 'member_profile_form_controller.dart';
import 'member_profile_section_card.dart';
import 'member_two_fields.dart';

/// "Datos personales": names, birth date, gender, marital status, occupation
/// and baptism date.
class MemberPersonalFields extends StatelessWidget {
  final MemberProfileFormController form;
  final VoidCallback onChanged;

  const MemberPersonalFields({
    super.key,
    required this.form,
    required this.onChanged,
  });

  static const _genders = {'male': 'Masculino', 'female': 'Femenino'};
  static const _maritals = {
    'single': 'Soltero/a',
    'married': 'Casado/a',
    'divorced': 'Divorciado/a',
    'widowed': 'Viudo/a',
    'free_union': 'Unión libre',
  };

  @override
  Widget build(BuildContext context) {
    return MemberProfileSectionCard(
      title: context.tr('Datos personales'),
      children: [
        TextField(
          key: const ValueKey('profile_first_name'),
          controller: form.firstNameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: context.tr('Nombres')),
        ),
        TextField(
          key: const ValueKey('profile_last_name'),
          controller: form.lastNameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: context.tr('Apellidos')),
        ),
        MemberTwoFields(
          first: MemberDateField(
            key: const ValueKey('profile_birth_date'),
            label: context.tr('Nacimiento'),
            value: form.birthDate,
            onChanged: (v) {
              form.birthDate = v;
              onChanged();
            },
          ),
          second: MemberOptionDropdown(
            id: 'profile_gender',
            label: context.tr('Género'),
            options: _genders,
            value: form.gender,
            onChanged: (v) {
              form.gender = v;
              onChanged();
            },
          ),
        ),
        MemberOptionDropdown(
          id: 'profile_marital',
          label: context.tr('Estado civil'),
          options: _maritals,
          value: form.maritalStatus,
          onChanged: (v) {
            form.maritalStatus = v;
            onChanged();
          },
        ),
        TextField(
          key: const ValueKey('profile_occupation'),
          controller: form.occupationCtrl,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: context.tr('Ocupación'),
            hintText: context.tr('Ej. Docente, comerciante…'),
          ),
        ),
        MemberDateField(
          key: const ValueKey('profile_baptism_date'),
          label: context.tr('Fecha de bautismo'),
          value: form.baptismDate,
          initialDate: DateTime.now(),
          onChanged: (v) {
            form.baptismDate = v;
            onChanged();
          },
        ),
      ],
    );
  }
}
