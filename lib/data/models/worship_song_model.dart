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
    super.originalKey,
    super.description,
    super.structure,
    super.sectionNotes,
    super.folderIds,
    super.filesCount,
    super.isFavorite,
    super.lyricMatch,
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
      originalKey: worshipStr(a['original_key']),
      description: worshipStr(a['description']),
      structure: partsFromJson(a['structure']),
      sectionNotes: _notes(a['section_notes']),
      folderIds: a['folder_ids'] is List
          ? (a['folder_ids'] as List).map(worshipInt).whereType<int>().toList()
          : const [],
      filesCount: worshipInt(a['files_count']) ?? 0,
      isFavorite: worshipBool(a['is_favorite']),
      lyricMatch: worshipStr(a['lyric_match']),
    );
  }

  /// Parts arrive as `{name, repeat}`; a plain name (old format) plays once.
  static List<WorshipSongPart> partsFromJson(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final p in raw)
        if (p is Map && worshipStr(p['name']) != null)
          WorshipSongPart(
            name: worshipStr(p['name'])!,
            repeat: worshipInt(p['repeat']) ?? 1,
          )
        else if (p is String)
          WorshipSongPart(name: p),
    ];
  }

  static Map<String, String> _notes(Object? raw) => raw is Map
      ? {
          for (final e in raw.entries)
            if (e.value != null && '${e.value}'.trim().isNotEmpty)
              '${e.key}': '${e.value}',
        }
      : const {};

  static Map<String, dynamic> draftToJson(WorshipSongDraft d) => {
    'title': d.title,
    'artist': d.artist,
    'default_key': d.defaultKey,
    'tempo': d.tempo,
    'time_signature': d.timeSignature,
    'themes': d.themes,
    'content': d.content,
    'visibility': d.shared ? 'shared' : 'private',
    'description': d.description,
    'structure': [for (final p in d.structure) p.toJson()],
    'section_notes': d.sectionNotes,
    'folder_ids': ?d.folderIds,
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
