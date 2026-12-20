/// A child of the member's family, with the care notes the teachers see.
class KidChild {
  final int id;
  final String firstName;
  final String fullName;
  final DateTime? birthDate;
  final int? ageMonths;
  final String? allergies;
  final String? medicalNotes;
  final String? suggestedRoom;

  const KidChild({
    required this.id,
    required this.firstName,
    required this.fullName,
    this.birthDate,
    this.ageMonths,
    this.allergies,
    this.medicalNotes,
    this.suggestedRoom,
  });

  bool get hasAllergies => (allergies ?? '').trim().isNotEmpty;
}

/// The member's family as the check-in sees it.
class KidsFamily {
  final String name;
  final List<KidChild> children;

  const KidsFamily({required this.name, this.children = const []});
}
