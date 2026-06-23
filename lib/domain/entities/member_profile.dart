class MemberProfile {
  final int id;
  final String firstName;
  final String lastName;
  final String fullName;
  final String? email;
  final String? phone;
  final String? documentType;
  final String documentNumber;
  final int? churchId;

  const MemberProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.documentNumber,
    this.email,
    this.phone,
    this.documentType,
    this.churchId,
  });
}
