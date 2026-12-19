/// A short message of encouragement left on a prayer request.
class PrayerEncouragement {
  final int id;
  final String body;
  final String status;
  final String? authorName;
  final bool isMine;
  final DateTime? createdAt;

  const PrayerEncouragement({
    required this.id,
    required this.body,
    this.status = 'published',
    this.authorName,
    this.isMine = false,
    this.createdAt,
  });

  bool get isPending => status == 'pending';
}
