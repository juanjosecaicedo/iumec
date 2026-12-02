import '../../domain/entities/worship_member_preferences.dart';
import '../../domain/entities/worship_song_preferences.dart';
import 'worship_json.dart';

class WorshipPreferencesModel {
  static WorshipSongPreferences songFromJson(Map<String, dynamic> json) {
    final a = worshipAttrs(json);
    return WorshipSongPreferences(
      capo: worshipInt(a['capo']) ?? 0,
      key: worshipStr(a['key']),
      autoscrollSpeed: worshipInt(a['autoscroll_speed']),
    );
  }

  /// `key` and `autoscroll_speed` are sent as null to clear them.
  static Map<String, dynamic> songToJson(WorshipSongPreferences p) => {
    'capo': p.capo,
    'key': p.key,
    'autoscroll_speed': p.autoscrollSpeed,
  };

  static Map<String, dynamic> memberToJson(WorshipMemberPreferences p) => {
    'song_view': p.songView,
    'chord_notation': p.chordNotation,
    'font_size': p.fontSize,
    'lyrics_weight': p.lyricsWeight,
    'chords_weight': p.chordsWeight,
    'compact_view': p.compactView,
    'two_columns': p.twoColumns,
    'chord_color': p.chordColor,
    'notes_color': p.notesColor,
    'show_details': p.showDetails,
  };
}
