import '../../domain/entities/worship_song_chart.dart';
import 'worship_json.dart';

class WorshipSongChartModel extends WorshipSongChart {
  const WorshipSongChartModel({
    required super.songId,
    required super.title,
    required super.defaultKey,
    required super.soundingKey,
    required super.shapeKey,
    required super.capo,
    required super.view,
    required super.notation,
    required super.compactView,
    required super.twoColumns,
    required super.fontSize,
    required super.lyricsWeight,
    required super.chordsWeight,
    required super.content,
    super.artist,
    super.autoscrollSpeed,
    super.note,
    super.chordColor,
    super.notesColor,
    super.showDetails,
    super.description,
    super.sections,
  });

  /// The chart is a plain object wrapped in `data`.
  factory WorshipSongChartModel.fromJson(Map<String, dynamic> json) {
    final d = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final defaultKey = worshipStr(d['default_key']) ?? 'C';
    final sounding = worshipStr(d['sounding_key']) ?? defaultKey;
    return WorshipSongChartModel(
      songId: worshipInt(d['song_id']) ?? 0,
      title: worshipStr(d['title']) ?? '',
      artist: worshipStr(d['artist']),
      defaultKey: defaultKey,
      soundingKey: sounding,
      shapeKey: worshipStr(d['shape_key']) ?? sounding,
      capo: worshipInt(d['capo']) ?? 0,
      view: worshipStr(d['view']) ?? 'both',
      notation: worshipStr(d['notation']) ?? 'american',
      compactView: worshipBool(d['compact_view']),
      twoColumns: worshipBool(d['two_columns']),
      fontSize: worshipInt(d['font_size']) ?? 18,
      lyricsWeight: worshipStr(d['lyrics_weight']) ?? 'regular',
      chordsWeight: worshipStr(d['chords_weight']) ?? 'bold',
      autoscrollSpeed: worshipInt(d['autoscroll_speed']),
      note: worshipStr(d['note']),
      content: worshipStr(d['content']) ?? '',
      chordColor: worshipStr(d['chord_color']) ?? 'green',
      notesColor: worshipStr(d['notes_color']) ?? 'amber',
      showDetails: worshipBool(d['show_details'], true),
      description: worshipStr(d['description']),
      sections: [
        if (d['sections'] is List)
          for (final s in (d['sections'] as List).whereType<Map>())
            if (worshipStr(s['name']) != null)
              WorshipChartSection(
                name: worshipStr(s['name'])!,
                repeat: worshipInt(s['repeat']) ?? 1,
                note: worshipStr(s['note']),
              ),
      ],
    );
  }
}
