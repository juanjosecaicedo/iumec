import 'dart:typed_data';

/// A photo taken or chosen on the phone, already read into memory.
class KidPhoto {
  final Uint8List bytes;
  final String name;

  const KidPhoto({required this.bytes, required this.name});
}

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

/// A new authorized person with the photo the parent took or chose.
class NewKidPickupPerson {
  final String name;
  final String? relationship;
  final String? documentLast4;
  final DateTime? expiresAt;
  final KidPhoto photo;

  const NewKidPickupPerson({
    required this.name,
    this.relationship,
    this.documentLast4,
    this.expiresAt,
    required this.photo,
  });
}
