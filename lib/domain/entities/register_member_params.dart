class RegisterMemberParams {
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String? documentType;
  final String? documentNumber;
  final String? birthDate;
  final String? gender;
  final String? maritalStatus;
  final String? address;
  final int? churchId;
  final String? membershipDate;
  final bool madeDecision;
  final String? decisionDate;
  final bool baptized;
  final String? baptismDate;
  final String status;
  final List<String> skills;
  final String? notes;

  const RegisterMemberParams({
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.documentType,
    this.documentNumber,
    this.birthDate,
    this.gender,
    this.maritalStatus,
    this.address,
    this.churchId,
    this.membershipDate,
    this.madeDecision = false,
    this.decisionDate,
    this.baptized = false,
    this.baptismDate,
    this.status = 'active',
    this.skills = const [],
    this.notes,
  });
}
