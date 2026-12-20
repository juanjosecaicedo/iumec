/// Someone allowed to pick up the family's children.
class KidPickupPerson {
  final int id;
  final String name;
  final String? relationship;
  final bool isGuardian;
  final bool hasPhoto;
  final String? documentLast4;
  final DateTime? expiresAt;

  const KidPickupPerson({
    required this.id,
    required this.name,
    this.relationship,
    this.isGuardian = false,
    this.hasPhoto = false,
    this.documentLast4,
    this.expiresAt,
  });
}

/// A new authorized person; the photo is a local file chosen by the parent.
class NewKidPickupPerson {
  final String name;
  final String? relationship;
  final String? documentLast4;
  final DateTime? expiresAt;
  final String photoPath;

  const NewKidPickupPerson({
    required this.name,
    this.relationship,
    this.documentLast4,
    this.expiresAt,
    required this.photoPath,
  });
}
