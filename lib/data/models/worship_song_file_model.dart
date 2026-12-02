import '../../domain/entities/worship_song_file.dart';
import 'worship_json.dart';

class WorshipSongFileModel extends WorshipSongFile {
  const WorshipSongFileModel({
    required super.id,
    required super.kind,
    required super.name,
    super.mimeType,
    super.url,
  });

  factory WorshipSongFileModel.fromJson(Map<String, dynamic> json) {
    final a = worshipAttrs(json);
    return WorshipSongFileModel(
      id: worshipInt(a['id']) ?? 0,
      kind: worshipStr(a['kind']) ?? 'document',
      name: worshipStr(a['name']) ?? '',
      mimeType: worshipStr(a['mime_type']),
      url: worshipStr(a['url']),
    );
  }

  static List<WorshipSongFile> listFromJson(Map<String, dynamic> json) {
    final raw = json['data'] is List ? json['data'] as List : const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(WorshipSongFileModel.fromJson)
        .toList();
  }
}
