/// A child the parent adds to the family from the app.
class NewKid {
  final String firstName;
  final String lastName;
  final DateTime birthDate;
  final String? gender;
  final String? allergies;
  final String? medicalNotes;

  const NewKid({
    required this.firstName,
    required this.lastName,
    required this.birthDate,
    this.gender,
    this.allergies,
    this.medicalNotes,
  });
}
