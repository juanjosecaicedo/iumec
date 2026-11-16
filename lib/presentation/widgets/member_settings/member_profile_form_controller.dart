import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_settings.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/member_settings_provider.dart';

class MemberProfileFormController {
  final int memberId;
  final TextEditingController firstNameCtrl;
  final TextEditingController lastNameCtrl;
  final TextEditingController birthDateCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController addressCtrl;
  final TextEditingController emergencyCtrl;
  final TextEditingController emergencyPhoneCtrl;
  final TextEditingController emergencyRelationshipCtrl;
  String? gender;
  String? maritalStatus;

  MemberProfileFormController(MemberFullProfile p)
      : memberId = p.id,
        firstNameCtrl = TextEditingController(text: p.firstName),
        lastNameCtrl = TextEditingController(text: p.lastName),
        birthDateCtrl = TextEditingController(text: p.birthDate ?? ''),
        emailCtrl = TextEditingController(text: p.email ?? ''),
        phoneCtrl = TextEditingController(text: p.phone ?? ''),
        addressCtrl = TextEditingController(text: p.address ?? ''),
        emergencyCtrl = TextEditingController(text: p.emergencyContact ?? ''),
        emergencyPhoneCtrl =
            TextEditingController(text: p.emergencyContactPhone ?? ''),
        emergencyRelationshipCtrl =
            TextEditingController(text: p.emergencyContactRelationship ?? ''),
        gender = p.gender,
        maritalStatus = p.maritalStatus;

  void dispose() {
    for (final c in [
      firstNameCtrl,
      lastNameCtrl,
      birthDateCtrl,
      emailCtrl,
      phoneCtrl,
      addressCtrl,
      emergencyCtrl,
      emergencyPhoneCtrl,
      emergencyRelationshipCtrl,
    ]) {
      c.dispose();
    }
  }

  Future<void> save(BuildContext context, MemberSettingsProvider p) async {
    final birth = birthDateCtrl.text.trim();
    final ok = await p.saveContact(
      memberId: memberId,
      firstName: firstNameCtrl.text.trim(),
      lastName: lastNameCtrl.text.trim(),
      birthDate: birth.isEmpty ? null : birth,
      gender: gender,
      maritalStatus: maritalStatus,
      email: emailCtrl.text.trim(),
      phone: phoneCtrl.text.trim(),
      address: addressCtrl.text.trim(),
      emergencyContact: emergencyCtrl.text.trim(),
      emergencyContactPhone: emergencyPhoneCtrl.text.trim(),
      emergencyContactRelationship: emergencyRelationshipCtrl.text.trim(),
    );
    if (!context.mounted) return;
    if (ok && p.profile != null) {
      try {
        await context
            .read<MemberSessionProvider>()
            .syncFromFullProfile(p.profile!);
      } catch (_) {
        // Optional when MemberSessionProvider is not in the widget tree
      }
    }
    if (!context.mounted) return;
    final msg = ok
        ? context.tr('Perfil actualizado')
        : (p.actionError ?? context.tr('No se pudo guardar los cambios.'));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
