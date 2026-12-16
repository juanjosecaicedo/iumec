/// A video picked on the device for the daily verse, before it is uploaded.
class DailyVerseVideoFile {
  final String name;
  final String mimeType;
  final int sizeBytes;
  final int? durationSeconds;

  /// Where the bytes are: a file path, or a blob URL on the web.
  final String path;
  final Stream<List<int>> Function() openRead;

  const DailyVerseVideoFile({
    required this.name,
    required this.mimeType,
    required this.sizeBytes,
    required this.path,
    required this.openRead,
    this.durationSeconds,
  });

  String get extension => name.contains('.') ? name.split('.').last.toLowerCase() : '';
}

/// The video once it is on the server, as the verse form sends it.
class DailyVerseUploadedVideo {
  final String path;
  final String originalName;
  final String mimeType;
  final int sizeBytes;
  final int? durationSeconds;

  const DailyVerseUploadedVideo({
    required this.path,
    required this.originalName,
    required this.mimeType,
    required this.sizeBytes,
    this.durationSeconds,
  });

  Map<String, dynamic> toPayload() => {
        'video_path': path,
        'video_original_name': originalName,
        'video_mime_type': mimeType,
        'video_size_bytes': sizeBytes,
        if (durationSeconds != null && durationSeconds! > 0) 'video_duration_seconds': durationSeconds,
      };
}
