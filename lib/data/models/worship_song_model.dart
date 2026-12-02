import '../../domain/entities/worship_song.dart';
import 'worship_json.dart';

class WorshipSongModel extends WorshipSong {
  const WorshipSongModel({
    required super.id,
    required super.churchId,
    required super.visibility,
    required super.title,
    required super.defaultKey,
    super.churchName,
    super.artist,
    super.tempo,
    super.timeSignature,
    super.themes,
    super.content,
  });

  /// Accepts a resource `{"data": {...}}` or the bare `{id, attributes}` item.
  factory WorshipSongModel.fromJson(Map<String, dynamic> json) {
    final a = worshipAttrs(json);
    final themes = a['themes'];
    return WorshipSongModel(
      id: worshipInt(a['id']) ?? 0,
      churchId: worshipInt(a['church_id']) ?? 0,
      churchName: worshipStr(a['church_name']),
      visibility: worshipStr(a['visibility']) ?? 'private',
      title: worshipStr(a['title']) ?? '',
      artist: worshipStr(a['artist']),
      defaultKey: worshipStr(a['default_key']) ?? 'C',
      tempo: worshipInt(a['tempo']),
      timeSignature: worshipStr(a['time_signature']),
      themes: themes is List ? themes.map((e) => '$e').toList() : const [],
      content: worshipStr(a['content']),
    );
  }

  static Map<String, dynamic> draftToJson(WorshipSongDraft d) => {
    'title': d.title,
    'artist': d.artist,
    'default_key': d.defaultKey,
    'tempo': d.tempo,
    'time_signature': d.timeSignature,
    'themes': d.themes,
    'content': d.content,
    'visibility': d.shared ? 'shared' : 'private',
  };
}

class WorshipSongPageModel extends WorshipSongPage {
  const WorshipSongPageModel({
    required super.items,
    required super.currentPage,
    required super.lastPage,
    required super.total,
  });

  factory WorshipSongPageModel.fromJson(Map<String, dynamic> json) {
    final raw = json['data'] is List ? json['data'] as List : const [];
    final items = raw
        .whereType<Map<String, dynamic>>()
        .map(WorshipSongModel.fromJson)
        .toList();
    final meta = json['meta'] is Map<String, dynamic>
        ? json['meta'] as Map<String, dynamic>
        : null;
    return WorshipSongPageModel(
      items: items,
      currentPage: worshipInt(meta?['current_page']) ?? 1,
      lastPage: worshipInt(meta?['last_page']) ?? 1,
      total: worshipInt(meta?['total']) ?? items.length,
    );
  }
}
