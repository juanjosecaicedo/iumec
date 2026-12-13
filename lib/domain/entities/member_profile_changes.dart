/// What a member edits on their profile. A null field is left as it is; an
/// empty string clears it.
class MemberProfileChanges {
  final String? firstName;
  final String? lastName;
  final String? address;
  final String? city;
  final String? birthDate;
  final String? baptismDate;
  final String? gender;
  final String? maritalStatus;
  final String? occupation;
  final String? emergencyContact;
  final String? emergencyContactPhone;
  final String? emergencyContactRelationship;

  /// The church the member now attends; null keeps the current one.
  final int? churchId;

  const MemberProfileChanges({
    this.firstName,
    this.lastName,
    this.address,
    this.city,
    this.birthDate,
    this.baptismDate,
    this.gender,
    this.maritalStatus,
    this.occupation,
    this.emergencyContact,
    this.emergencyContactPhone,
    this.emergencyContactRelationship,
    this.churchId,
  });

  const MemberProfileChanges.church(int this.churchId)
      : firstName = null,
        lastName = null,
        address = null,
        city = null,
        birthDate = null,
        baptismDate = null,
        gender = null,
        maritalStatus = null,
        occupation = null,
        emergencyContact = null,
        emergencyContactPhone = null,
        emergencyContactRelationship = null;
}
