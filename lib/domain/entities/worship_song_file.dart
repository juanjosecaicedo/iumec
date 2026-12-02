/// An audio, document, image or link attached to a song.
class WorshipSongFile {
  final int id;
  final String kind; // audio | document | image | link
  final String name;
  final String? mimeType;
  final String? url;

  const WorshipSongFile({
    required this.id,
    required this.kind,
    required this.name,
    this.mimeType,
    this.url,
  });

  bool get isAudio => kind == 'audio';
}
