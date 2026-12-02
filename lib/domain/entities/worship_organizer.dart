enum WorshipOrganizerRole {
  administrativeDirector('administrative_director'),
  musicDirector('music_director'),
  scheduler('scheduler'),
  songEditor('song_editor');

  final String value;
  const WorshipOrganizerRole(this.value);

  static WorshipOrganizerRole? fromValue(String value) {
    for (final r in WorshipOrganizerRole.values) {
      if (r.value == value) return r;
    }
    return null;
  }
}

class WorshipOrganizer {
  final int id;
  final int memberId;
  final String fullName;
  final WorshipOrganizerRole role;

  const WorshipOrganizer({
    required this.id,
    required this.memberId,
    required this.fullName,
    required this.role,
  });
}
