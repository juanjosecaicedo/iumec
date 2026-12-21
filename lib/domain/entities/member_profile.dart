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
  final String? churchName;
  final String? churchAddress;
  final String? churchCity;
  final double? churchLatitude;
  final double? churchLongitude;
  final String? avatarUrl;
  final String? avatarColor;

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
    this.churchName,
    this.churchAddress,
    this.churchCity,
    this.churchLatitude,
    this.churchLongitude,
    this.avatarUrl,
    this.avatarColor,
  });
}
