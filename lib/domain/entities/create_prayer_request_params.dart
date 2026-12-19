class CreatePrayerRequestParams {
  final int memberId;
  final String title;
  final String description;
  final String visibility;
  final String category;
  final bool isUrgent;

  const CreatePrayerRequestParams({
    required this.memberId,
    required this.title,
    required this.description,
    this.visibility = 'public',
    this.category = 'other',
    this.isUrgent = false,
  });
}
