import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/member_settings.dart';
import 'member_church_card.dart';
import 'member_contact_fields.dart';
import 'member_emergency_fields.dart';
import 'member_personal_fields.dart';
import 'member_profile_form_controller.dart';
import 'member_save_button.dart';

/// "Datos": church, personal data, contact and emergency contact. On phones
/// the church card leads the list and the save button stays at the bottom.
class MemberDataSection extends StatelessWidget {
  final MemberFullProfile profile;
  final MemberProfileFormController form;
  final VoidCallback onChanged;
  final bool wide;

  const MemberDataSection({
    super.key,
    required this.profile,
    required this.form,
    required this.onChanged,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    final cards = [
      if (!wide) MemberChurchCard(profile: profile),
      MemberPersonalFields(form: form, onChanged: onChanged),
      MemberContactFields(profile: profile, form: form),
      MemberEmergencyFields(form: form, onChanged: onChanged),
      if (wide) MemberSaveButton(form: form),
    ];
    final list = ListView.separated(
      padding: wide
          ? const EdgeInsets.only(bottom: 24)
          : const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: cards.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (_, i) => cards[i],
    );
    if (wide) return list;
    return Column(
      children: [
        Expanded(child: list),
        MemberSaveButton(form: form, pinned: true),
      ],
    );
  }
}
