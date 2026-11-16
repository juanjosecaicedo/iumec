class CreatePrayerRequestParams {
  final int memberId;
  final String title;
  final String description;
  final String visibility;

  const CreatePrayerRequestParams({
    required this.memberId,
    required this.title,
    required this.description,
    this.visibility = 'public',
  });
}
