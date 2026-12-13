import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_contact_field.dart';
import '../../../domain/entities/member_settings.dart';
import 'contact_change/open_member_contact_change.dart';
import 'member_contact_row.dart';
import 'member_profile_form_controller.dart';
import 'member_profile_section_card.dart';

/// "Contacto y dirección": email and phone (changed with a code), address
/// and city.
class MemberContactFields extends StatelessWidget {
  final MemberFullProfile profile;
  final MemberProfileFormController form;

  const MemberContactFields({
    super.key,
    required this.profile,
    required this.form,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return MemberProfileSectionCard(
      title: context.tr('Contacto y dirección'),
      children: [
        MemberContactRow(
          key: const ValueKey('profile_email'),
          label: context.tr('Correo electrónico'),
          value: profile.email,
          onChange: () =>
              openMemberContactChange(context, MemberContactField.email),
        ),
        MemberContactRow(
          key: const ValueKey('profile_phone'),
          label: context.tr('Teléfono'),
          value: profile.phone,
          onChange: () =>
              openMemberContactChange(context, MemberContactField.phone),
        ),
        Text(
          context.tr(
            'Al cambiar tu correo o teléfono te enviaremos un código para confirmarlo.',
          ),
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: cs.onSurfaceVariant),
        ),
        TextField(
          key: const ValueKey('profile_address'),
          controller: form.addressCtrl,
          keyboardType: TextInputType.streetAddress,
          decoration: InputDecoration(
            labelText: context.tr('Dirección'),
            hintText: context.tr('Calle, número, barrio'),
          ),
        ),
        TextField(
          key: const ValueKey('profile_city'),
          controller: form.cityCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: context.tr('Ciudad o municipio'),
          ),
        ),
      ],
    );
  }
}
