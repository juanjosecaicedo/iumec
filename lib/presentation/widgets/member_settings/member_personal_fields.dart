import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'member_profile_form_controller.dart';

class MemberPersonalFields extends StatelessWidget {
  final MemberProfileFormController form;
  final ValueChanged<String?> onGenderChanged;
  final ValueChanged<String?> onMaritalChanged;
  final VoidCallback onPickBirthDate;

  const MemberPersonalFields({
    super.key,
    required this.form,
    required this.onGenderChanged,
    required this.onMaritalChanged,
    required this.onPickBirthDate,
  });

  static const _genders = ['male', 'female'];
  static const _maritals = ['single', 'married', 'divorced', 'widowed', 'free_union'];

  @override
  Widget build(BuildContext context) {
    final safeGender = _genders.contains(form.gender) ? form.gender : null;
    final safeMarital = _maritals.contains(form.maritalStatus) ? form.maritalStatus : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('profile_first_name'),
          controller: form.firstNameCtrl,
          decoration: InputDecoration(
            labelText: context.tr('Nombres'),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('profile_last_name'),
          controller: form.lastNameCtrl,
          decoration: InputDecoration(
            labelText: context.tr('Apellidos'),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('profile_birth_date'),
          controller: form.birthDateCtrl,
          readOnly: true,
          onTap: onPickBirthDate,
          decoration: InputDecoration(
            labelText: context.tr('Fecha de nacimiento'),
            hintText: 'YYYY-MM-DD',
            suffixIcon: const Icon(Icons.calendar_today_outlined),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: ValueKey('profile_gender_$safeGender'),
          initialValue: safeGender,
          decoration: InputDecoration(
            labelText: context.tr('Género'),
            border: const OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem(value: 'male', child: Text(context.tr('Masculino'))),
            DropdownMenuItem(value: 'female', child: Text(context.tr('Femenino'))),
          ],
          onChanged: onGenderChanged,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: ValueKey('profile_marital_$safeMarital'),
          initialValue: safeMarital,
          decoration: InputDecoration(
            labelText: context.tr('Estado civil'),
            border: const OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem(value: 'single', child: Text(context.tr('Soltero/a'))),
            DropdownMenuItem(value: 'married', child: Text(context.tr('Casado/a'))),
            DropdownMenuItem(value: 'divorced', child: Text(context.tr('Divorciado/a'))),
            DropdownMenuItem(value: 'widowed', child: Text(context.tr('Viudo/a'))),
            DropdownMenuItem(value: 'free_union', child: Text(context.tr('Unión libre'))),
          ],
          onChanged: onMaritalChanged,
        ),
      ],
    );
  }
}
