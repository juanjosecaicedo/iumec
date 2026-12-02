import '../../domain/entities/worship_song_folder.dart';
import 'worship_json.dart';

class WorshipSongFolderModel extends WorshipSongFolder {
  const WorshipSongFolderModel({
    required super.id,
    required super.name,
    super.songsCount,
  });

  factory WorshipSongFolderModel.fromJson(Map<String, dynamic> json) {
    final a = worshipAttrs(json);
    return WorshipSongFolderModel(
      id: worshipInt(a['id']) ?? 0,
      name: worshipStr(a['name']) ?? '',
      songsCount: worshipInt(a['songs_count']) ?? 0,
    );
  }

  static List<WorshipSongFolder> listFromJson(Map<String, dynamic> json) {
    final raw = json['data'] is List ? json['data'] as List : const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(WorshipSongFolderModel.fromJson)
        .toList();
  }
}
