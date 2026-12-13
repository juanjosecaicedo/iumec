import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_profile_changes.dart';
import '../../../domain/entities/member_settings.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/member_settings_provider.dart';

/// Holds what the member is editing in "Datos" until it is saved. Email and
/// phone are not here: they change with a confirmation code.
class MemberProfileFormController {
  final int memberId;
  final firstNameCtrl = TextEditingController();
  final lastNameCtrl = TextEditingController();
  final occupationCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final emergencyCtrl = TextEditingController();
  final emergencyPhoneCtrl = TextEditingController();
  String? birthDate;
  String? baptismDate;
  String? gender;
  String? maritalStatus;
  String? emergencyRelationship;

  MemberProfileFormController(MemberFullProfile p) : memberId = p.id {
    firstNameCtrl.text = p.firstName;
    lastNameCtrl.text = p.lastName;
    occupationCtrl.text = p.occupation ?? '';
    addressCtrl.text = p.address ?? '';
    cityCtrl.text = p.city ?? '';
    emergencyCtrl.text = p.emergencyContact ?? '';
    emergencyPhoneCtrl.text = p.emergencyContactPhone ?? '';
    birthDate = p.birthDate;
    baptismDate = p.baptismDate;
    gender = p.gender;
    maritalStatus = p.maritalStatus;
    emergencyRelationship = p.emergencyContactRelationship;
  }

  MemberProfileChanges get changes => MemberProfileChanges(
        firstName: firstNameCtrl.text,
        lastName: lastNameCtrl.text,
        occupation: occupationCtrl.text,
        address: addressCtrl.text,
        city: cityCtrl.text,
        birthDate: birthDate ?? '',
        baptismDate: baptismDate ?? '',
        gender: gender,
        maritalStatus: maritalStatus,
        emergencyContact: emergencyCtrl.text,
        emergencyContactPhone: emergencyPhoneCtrl.text,
        emergencyContactRelationship: emergencyRelationship ?? '',
      );

  void dispose() {
    for (final c in [
      firstNameCtrl,
      lastNameCtrl,
      occupationCtrl,
      addressCtrl,
      cityCtrl,
      emergencyCtrl,
      emergencyPhoneCtrl,
    ]) {
      c.dispose();
    }
  }

  Future<void> save(BuildContext context, MemberSettingsProvider p) async {
    final ok = await p.saveProfile(memberId: memberId, changes: changes);
    if (!context.mounted) return;
    if (ok) await syncSession(context, p);
    if (!context.mounted) return;
    final msg = ok
        ? context.tr('Perfil actualizado')
        : (p.actionError ?? context.tr('No se pudo guardar los cambios.'));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  /// Copies the saved profile into the signed-in session (name, church…).
  static Future<void> syncSession(
    BuildContext context,
    MemberSettingsProvider p,
  ) async {
    if (p.profile == null) return;
    try {
      await context.read<MemberSessionProvider>().syncFromFullProfile(p.profile!);
    } catch (_) {
      // Optional when MemberSessionProvider is not in the widget tree.
    }
  }
}
