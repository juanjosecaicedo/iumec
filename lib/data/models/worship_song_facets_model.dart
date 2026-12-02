import '../../domain/entities/worship_song_facets.dart';
import 'worship_json.dart';

class WorshipSongFacetsModel extends WorshipSongFacets {
  const WorshipSongFacetsModel({
    super.keys,
    super.themes,
    super.artists,
    super.churches,
    super.tempoMin,
    super.tempoMax,
  });

  /// `{data: {keys, themes, churches: [{id, name}], tempo: {min, max}}}`
  factory WorshipSongFacetsModel.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    final d = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final tempo = d['tempo'] is Map<String, dynamic>
        ? d['tempo'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return WorshipSongFacetsModel(
      keys: _strings(d['keys']),
      themes: _strings(d['themes']),
      artists: _strings(d['artists']),
      churches: [
        if (d['churches'] is List)
          for (final c in (d['churches'] as List).whereType<Map>())
            if (worshipInt(c['id']) != null)
              WorshipSourceChurch(
                id: worshipInt(c['id'])!,
                name: worshipStr(c['name']) ?? '',
              ),
      ],
      tempoMin: worshipInt(tempo['min']),
      tempoMax: worshipInt(tempo['max']),
    );
  }

  static List<String> _strings(Object? v) =>
      v is List ? [for (final e in v) '$e'] : const [];
}
