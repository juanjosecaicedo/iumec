import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/worship_preferences_model.dart';
import 'package:iumec/data/models/worship_song_chart_model.dart';
import 'package:iumec/data/models/worship_song_file_model.dart';
import 'package:iumec/data/models/worship_song_model.dart';
import 'package:iumec/domain/entities/worship_song_preferences.dart';

void main() {
  test('song page reads JSON:API items and meta', () {
    final page = WorshipSongPageModel.fromJson({
      'data': [
        {
          'id': '12',
          'type': 'worship_songs',
          'attributes': {
            'church_id': 3,
            'church_name': 'Iglesia Norte',
            'visibility': 'shared',
            'title': 'Cuán grande es Él',
            'artist': null,
            'default_key': 'C',
            'tempo': 76,
            'time_signature': '4/4',
            'themes': ['Adoración'],
          },
        },
      ],
      'meta': {'current_page': 1, 'last_page': 3, 'total': 41},
    });
    expect(page.hasMore, isTrue);
    expect(page.total, 41);
    final s = page.items.single;
    expect(s.id, 12);
    expect(s.churchName, 'Iglesia Norte');
    expect(s.isShared, isTrue);
    expect(s.tempo, 76);
    expect(s.themes, ['Adoración']);
  });

  test('chart reads the plain object under data', () {
    final c = WorshipSongChartModel.fromJson({
      'data': {
        'song_id': 1,
        'title': 'Sublime gracia',
        'artist': 'John Newton',
        'default_key': 'G',
        'sounding_key': 'A',
        'shape_key': 'G',
        'capo': 2,
        'view': 'both',
        'notation': 'american',
        'compact_view': false,
        'two_columns': true,
        'font_size': 19,
        'lyrics_weight': 'regular',
        'chords_weight': 'bold',
        'autoscroll_speed': 40,
        'note': null,
        'content': '[A]Sublime',
      },
    });
    expect(c.soundingKey, 'A');
    expect(c.shapeKey, 'G');
    expect(c.capo, 2);
    expect(c.twoColumns, isTrue);
    expect(c.autoscrollSpeed, 40);
  });

  test('files list and preferences', () {
    final files = WorshipSongFileModel.listFromJson({
      'data': [
        {
          'id': '5',
          'type': 'worship_song_files',
          'attributes': {
            'kind': 'audio',
            'name': 'Versión original',
            'mime_type': 'audio/mpeg',
            'url': 'https://x/a.mp3',
          },
        },
      ],
    });
    expect(files.single.isAudio, isTrue);
    expect(files.single.id, 5);
    final prefs = WorshipPreferencesModel.songFromJson({
      'data': {
        'id': '1',
        'type': 'worship_song_preferences',
        'attributes': {
          'capo': 3,
          'key': 'A',
          'autoscroll_speed': null,
          'saved': true,
        },
      },
    });
    expect(prefs.capo, 3);
    expect(prefs.key, 'A');
    expect(
      WorshipPreferencesModel.songToJson(const WorshipSongPreferences(capo: 0)),
      {'capo': 0, 'key': null, 'autoscroll_speed': null},
    );
  });
}
