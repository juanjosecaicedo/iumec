/// What an organizer may do, as the API names it in `abilities`.
enum WorshipAbility {
  manageOrganizers('manage_organizers'),
  manageSettings('manage_settings'),
  schedule('schedule'),
  manageSongs('manage_songs'),
  manageSetlists('manage_setlists');

  final String value;
  const WorshipAbility(this.value);

  static WorshipAbility? fromValue(String value) {
    for (final a in WorshipAbility.values) {
      if (a.value == value) return a;
    }
    return null;
  }
}

/// What the signed-in member may see and do in the worship ministry.
class WorshipAccessInfo {
  final bool hasAccess;
  final Set<WorshipAbility> abilities;

  const WorshipAccessInfo({required this.hasAccess, this.abilities = const {}});

  bool can(WorshipAbility ability) => abilities.contains(ability);

  /// Has any organizer role, so the "Organizar" tab is useful to them.
  bool get isOrganizer => abilities.isNotEmpty;
}
