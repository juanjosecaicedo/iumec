/// A song or a moment (prayer, announcement) in the order of a service.
class WorshipSetlistItem {
  final int? id;
  final bool isSong;
  final String title;
  final String? description;
  final int? songId;
  final String? artist;

  /// For songs: the key played in this service.
  final String? key;
  final int? durationMinutes;
  final int? leadMemberId;
  final String? leadName;

  /// True when the service plays the song in another key than the library.
  final bool keyOverridden;
  final int? tempo;
  final String? timeSignature;

  const WorshipSetlistItem({
    this.id,
    required this.isSong,
    required this.title,
    this.description,
    this.songId,
    this.artist,
    this.key,
    this.durationMinutes,
    this.leadMemberId,
    this.leadName,
    this.keyOverridden = false,
    this.tempo,
    this.timeSignature,
  });

  WorshipSetlistItem withKey(String? value) => _copy(key: value);

  WorshipSetlistItem withLead(int? memberId, String? name) => _copy(
    leadMemberId: memberId,
    leadName: name,
    clearLead: memberId == null,
  );

  /// A moment with its title, notes, minutes and who takes it replaced.
  WorshipSetlistItem withMoment({
    required String title,
    String? description,
    int? minutes,
    int? leadMemberId,
    String? leadName,
  }) => WorshipSetlistItem(
    id: id,
    isSong: false,
    title: title,
    description: description,
    durationMinutes: minutes,
    leadMemberId: leadMemberId,
    leadName: leadMemberId == null ? null : leadName,
  );

  WorshipSetlistItem _copy({
    String? key,
    int? leadMemberId,
    String? leadName,
    bool clearLead = false,
  }) => WorshipSetlistItem(
    id: id,
    isSong: isSong,
    title: title,
    description: description,
    songId: songId,
    artist: artist,
    key: key ?? this.key,
    durationMinutes: durationMinutes,
    leadMemberId: clearLead ? null : (leadMemberId ?? this.leadMemberId),
    leadName: clearLead ? null : (leadName ?? this.leadName),
    keyOverridden: keyOverridden,
    tempo: tempo,
    timeSignature: timeSignature,
  );

  /// The shape `PUT worship/plans/{id}/setlist` expects for one item.
  Map<String, dynamic> toRequestJson() => {
    'type': isSong ? 'song' : 'moment',
    if (isSong) 'song_id': songId else 'title': title,
    if (description != null && description!.isNotEmpty)
      'description': description,
    if (isSong && key != null) 'key': key,
    if (durationMinutes != null) 'duration_minutes': durationMinutes,
    if (leadMemberId != null) 'lead_member_id': leadMemberId,
  };
}
