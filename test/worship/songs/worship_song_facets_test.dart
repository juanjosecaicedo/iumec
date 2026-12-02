import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/worship_song_facets_model.dart';
import 'package:iumec/domain/entities/worship_song_filters.dart';

void main() {
  test('facets read keys, themes, churches and the tempo range', () {
    final f = WorshipSongFacetsModel.fromJson({
      'data': {
        'keys': ['A', 'G'],
        'themes': ['Alabanza', 'Gracia'],
        'churches': [
          {'id': 4, 'name': 'Norte'},
        ],
        'tempo': {'min': 60, 'max': 120},
      },
    });
    expect(f.keys, ['A', 'G']);
    expect(f.themes, ['Alabanza', 'Gracia']);
    expect(f.churches.single.id, 4);
    expect(f.churches.single.name, 'Norte');
    expect(f.tempoMin, 60);
    expect(f.hasTempoRange, isTrue);
  });

  test('null or equal tempo bounds mean there is no range to choose', () {
    final empty = WorshipSongFacetsModel.fromJson({
      'data': {
        'keys': [],
        'themes': [],
        'churches': [],
        'tempo': {'min': null, 'max': null},
      },
    });
    expect(empty.hasTempoRange, isFalse);
    final same = WorshipSongFacetsModel.fromJson({
      'data': {
        'tempo': {'min': 72, 'max': 72},
      },
    });
    expect(same.hasTempoRange, isFalse);
    expect(WorshipSongFacetsModel.fromJson({}).keys, isEmpty);
  });

  test('filters build the query with source_church_id only when shared', () {
    final f = const WorshipSongFilters()
        .withKey('G')
        .withTheme('Gracia')
        .withChurch(7, 'Norte')
        .withTempo(80, 120);
    expect(f.isActive, isTrue);
    expect(f.toQuery(shared: true), {
      'key': 'G',
      'theme': 'Gracia',
      'source_church_id': '7',
      'tempo_min': '80',
      'tempo_max': '120',
    });
    expect(f.toQuery(shared: false).containsKey('source_church_id'), isFalse);
    expect(f.toQuery(shared: true).containsKey('church_id'), isFalse);
    expect(WorshipSongFilters.none.isActive, isFalse);
  });
}
