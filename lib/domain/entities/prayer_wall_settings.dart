/// A category the member can pick for a prayer request.
class PrayerCategory {
  final String value;
  final String label;

  const PrayerCategory({required this.value, required this.label});
}

/// Rules of the prayer wall of the member's church.
class PrayerWallSettings {
  final List<PrayerCategory> categories;
  final bool encouragementsEnabled;
  final bool encouragementsRequireReview;
  final int encouragementMaxLength;

  const PrayerWallSettings({
    this.categories = const [],
    this.encouragementsEnabled = true,
    this.encouragementsRequireReview = false,
    this.encouragementMaxLength = 280,
  });

  String labelFor(String value) {
    for (final category in categories) {
      if (category.value == value) return category.label;
    }
    return value;
  }
}
