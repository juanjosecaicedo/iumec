/// A song of the church's library that can be added to a setlist.
class WorshipSongOption {
  final int id;
  final String title;
  final String? artist;
  final String? defaultKey;

  const WorshipSongOption({
    required this.id,
    required this.title,
    this.artist,
    this.defaultKey,
  });
}
