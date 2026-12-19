/// A follow-up the author posts on their own prayer request.
class PrayerRequestUpdate {
  final int id;
  final String body;
  final DateTime? createdAt;

  const PrayerRequestUpdate({required this.id, required this.body, this.createdAt});
}
