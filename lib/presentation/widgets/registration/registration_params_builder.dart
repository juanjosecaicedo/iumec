import '../../../core/utils/registration_formatters.dart';
import '../../../domain/entities/register_member_params.dart';
import 'registration_form_controller.dart';

RegisterMemberParams buildRegisterMemberParams(
  RegistrationFormController ctrl,
) {
  final doc = ctrl.documentNumber.text.trim();
  final addr = ctrl.address.text.trim();
  final note = ctrl.notes.text.trim();
  final ph = ctrl.phone.text.trim();

  return RegisterMemberParams(
    firstName: ctrl.firstName.text.trim(),
    lastName: ctrl.lastName.text.trim(),
    email: ctrl.email.text.trim(),
    phone: ph.isEmpty ? null : '${ctrl.selectedCountry.dialCode}$ph',
    documentType: ctrl.documentType,
    documentNumber: doc.isEmpty ? null : doc,
    birthDate: ctrl.birthDate != null
        ? formatRegistrationDate(ctrl.birthDate!)
        : null,
    gender: ctrl.gender,
    maritalStatus: ctrl.maritalStatus,
    address: addr.isEmpty ? null : addr,
    churchId: ctrl.selectedChurchId != null
        ? int.tryParse(ctrl.selectedChurchId!)
        : null,
    membershipDate: ctrl.membershipDate != null
        ? formatRegistrationDate(ctrl.membershipDate!)
        : null,
    madeDecision: ctrl.madeDecision,
    decisionDate: ctrl.madeDecision && ctrl.decisionDate != null
        ? formatRegistrationDate(ctrl.decisionDate!)
        : null,
    baptized: ctrl.baptized,
    baptismDate: ctrl.baptized && ctrl.baptismDate != null
        ? formatRegistrationDate(ctrl.baptismDate!)
        : null,
    status: ctrl.status,
    skills: List.unmodifiable(ctrl.skills),
    notes: note.isEmpty ? null : note,
  );
}
