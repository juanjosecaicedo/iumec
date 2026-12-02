/// A group of songs of the church, such as "Navidad". Songs can be in several.
class WorshipSongFolder {
  final int id;
  final String name;
  final int songsCount;

  const WorshipSongFolder({
    required this.id,
    required this.name,
    this.songsCount = 0,
  });
}
