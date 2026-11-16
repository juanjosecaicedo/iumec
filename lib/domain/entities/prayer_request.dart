class PrayerRequest {
  final int id;
  final int churchId;
  final int? memberId;
  final String title;
  final String description;
  final String visibility;
  final String visibilityLabel;
  final String status;
  final String statusLabel;
  final DateTime? answeredAt;
  final String? answeredNote;
  final int prayersCount;
  final bool isModerated;
  final bool hasPrayed;
  final bool isOwner;
  final String? authorName;
  final String? churchName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PrayerRequest({
    required this.id,
    required this.churchId,
    this.memberId,
    required this.title,
    required this.description,
    required this.visibility,
    required this.visibilityLabel,
    required this.status,
    required this.statusLabel,
    this.answeredAt,
    this.answeredNote,
    this.prayersCount = 0,
    this.isModerated = false,
    this.hasPrayed = false,
    this.isOwner = false,
    this.authorName,
    this.churchName,
    this.createdAt,
    this.updatedAt,
  });

  bool get isAnswered => status == 'answered';
  bool get isActive => status == 'active';
  bool get isArchived => status == 'archived';
  bool get isAnonymous => visibility == 'anonymous';
  bool get isPastoralOnly => visibility == 'pastoral_only';
  bool get isPublic => visibility == 'public';

  PrayerRequest copyWith({
    String? status,
    String? statusLabel,
    DateTime? answeredAt,
    String? answeredNote,
    int? prayersCount,
    bool? hasPrayed,
  }) {
    return PrayerRequest(
      id: id,
      churchId: churchId,
      memberId: memberId,
      title: title,
      description: description,
      visibility: visibility,
      visibilityLabel: visibilityLabel,
      status: status ?? this.status,
      statusLabel: statusLabel ?? this.statusLabel,
      answeredAt: answeredAt ?? this.answeredAt,
      answeredNote: answeredNote ?? this.answeredNote,
      prayersCount: prayersCount ?? this.prayersCount,
      isModerated: isModerated,
      hasPrayed: hasPrayed ?? this.hasPrayed,
      isOwner: isOwner,
      authorName: authorName,
      churchName: churchName,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
