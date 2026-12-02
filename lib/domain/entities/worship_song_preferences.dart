/// What the member plays on one song. A null [key] means "the original".
class WorshipSongPreferences {
  final int capo;
  final String? key;
  final int? autoscrollSpeed;

  const WorshipSongPreferences({
    required this.capo,
    this.key,
    this.autoscrollSpeed,
  });
}
