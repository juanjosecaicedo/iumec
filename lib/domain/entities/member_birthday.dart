class MemberBirthday {
  final int id;
  final String firstName;
  final String lastName;
  final String fullName;
  final int birthMonth;
  final int birthDay;
  final String birthDate;
  final String? color;

  const MemberBirthday({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.birthMonth,
    required this.birthDay,
    required this.birthDate,
    this.color,
  });
}
