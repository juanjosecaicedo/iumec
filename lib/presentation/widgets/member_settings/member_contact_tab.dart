import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/registration_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/member_settings.dart';
import '../../providers/member_settings_provider.dart';
import 'member_contact_fields.dart';
import 'member_personal_fields.dart';
import 'member_profile_form_controller.dart';
import 'member_readonly_header.dart';

class MemberContactTab extends StatefulWidget {
  final MemberFullProfile profile;
  const MemberContactTab({super.key, required this.profile});

  @override
  State<MemberContactTab> createState() => _MemberContactTabState();
}

class _MemberContactTabState extends State<MemberContactTab> {
  late final MemberProfileFormController _form =
      MemberProfileFormController(widget.profile);

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final init = DateTime.tryParse(_form.birthDateCtrl.text) ?? DateTime(1995);
    final picked = await showDatePicker(
      context: context,
      initialDate: init,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _form.birthDateCtrl.text = formatRegistrationDate(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MemberSettingsProvider>();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MemberReadonlyHeader(profile: widget.profile),
          MemberPersonalFields(
            form: _form,
            onGenderChanged: (v) => setState(() => _form.gender = v),
            onMaritalChanged: (v) => setState(() => _form.maritalStatus = v),
            onPickBirthDate: _pickBirthDate,
          ),
          const SizedBox(height: 12),
          MemberContactFields(
            emailCtrl: _form.emailCtrl,
            phoneCtrl: _form.phoneCtrl,
            addressCtrl: _form.addressCtrl,
            emergencyCtrl: _form.emergencyCtrl,
            emergencyPhoneCtrl: _form.emergencyPhoneCtrl,
            emergencyRelationshipCtrl: _form.emergencyRelationshipCtrl,
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('profile_save_btn'),
            style: FilledButton.styleFrom(
              backgroundColor: LuminaFaithDesignSystem.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: p.submitting ? null : () => _form.save(context, p),
            child: Text(context.tr('Guardar Cambios')),
          ),
        ],
      ),
    );
  }
}
