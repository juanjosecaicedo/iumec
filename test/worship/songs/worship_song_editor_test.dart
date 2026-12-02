import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/core/utils/diatonic_chords.dart';
import 'package:iumec/core/utils/song_sections.dart';
import 'package:iumec/data/models/worship_song_chart_model.dart';
import 'package:iumec/data/models/worship_song_model.dart';
import 'package:iumec/domain/entities/worship_song.dart';
import 'package:iumec/domain/entities/worship_song_filters.dart';
import 'package:iumec/presentation/providers/worship_songs_provider.dart';
import 'fakes.dart';

void main() {
  group('SongSections', () {
    test('flags every section that repeats a name', () {
      expect(
        SongSections.duplicateIndexes(['Coro', 'Verso', ' coro ', '', '']),
        [0, 2],
      );
      expect(SongSections.duplicateIndexes(['Intro', 'Coro']), isEmpty);
    });

    const content = '[Verso 1]\n[G]Sublime [C]gracia\n\n{c: Coro}\n[C]Cuán dulce';

    test('splits labeled blocks and keeps their notes', () {
      final s = SongSections.parse(content, {'verso 1': 'Solo guitarra'});
      expect(s.map((e) => e.name), ['Verso 1', 'Coro']);
      expect(s.first.body, '[G]Sublime [C]gracia');
      expect(s.first.note, 'Solo guitarra');
    });

    test('a chord alone is not a label', () {
      expect(SongSections.label('[G]'), isNull);
      expect(SongSections.label('[Puente]'), 'Puente');
    });

    test('joins sections back without blank lines inside them', () {
      final out = SongSections.serialize(const [
        SongSectionText(name: 'Coro', body: '[C]uno\n\n[G]dos', note: 'Todos'),
        SongSectionText(body: 'intro sin nombre'),
      ]);
      expect(out, '[Coro]\n[C]uno\n[G]dos\n\nintro sin nombre');
      expect(SongSections.notes(const [
        SongSectionText(name: 'Coro', note: 'Todos'),
        SongSectionText(name: 'Verso'),
      ]), {'Coro': 'Todos'});
    });
  });

  test('diatonic chords follow the key and its spelling', () {
    expect(DiatonicChords.of('G').main, [
      'G', 'Am', 'Bm', 'C', 'D', 'Em', 'F#dim', //
    ]);
    expect(DiatonicChords.of('Dm').main.take(3), ['Dm', 'Edim', 'F']);
    expect(DiatonicChords.of('F').main[3], 'Bb');
    expect(DiatonicChords.of('H').main, isEmpty);
  });

  test('the song model reads parts, notes, files and saved state', () {
    final song = WorshipSongModel.fromJson({
      'data': {
        'id': '5',
        'attributes': {
          'church_id': 1,
          'title': 'Sublime gracia',
          'default_key': 'A',
          'original_key': 'G',
          'structure': [
            {'name': 'Coro', 'repeat': 2},
            'Verso 1',
          ],
          'section_notes': {'Coro': 'Banda completa'},
          'files_count': 3,
          'is_favorite': true,
          'lyric_match': 'Cuán dulce el son',
        },
      },
    });
    expect(song.structure.first.repeat, 2);
    expect(song.structure.last.name, 'Verso 1');
    expect(song.sectionNotes['Coro'], 'Banda completa');
    expect(song.hasFiles, isTrue);
    expect(song.isFavorite, isTrue);
    expect(song.lyricMatch, 'Cuán dulce el son');
    final json = WorshipSongModel.draftToJson(
      const WorshipSongDraft(
        title: 'x',
        defaultKey: 'G',
        structure: [WorshipSongPart(name: 'Coro', repeat: 3)],
      ),
    );
    expect(json['structure'], [
      {'name': 'Coro', 'repeat': 3},
    ]);
  });

  test('the chart model reads sections, colors and description', () {
    final chart = WorshipSongChartModel.fromJson({
      'data': {
        'content': '[Coro]\n[C]x',
        'chord_color': 'blue',
        'show_details': false,
        'description': 'Intro',
        'sections': [
          {'name': 'Coro', 'repeat': 2, 'note': 'Todos'},
        ],
      },
    });
    expect(chart.chordColor, 'blue');
    expect(chart.notesColor, 'amber');
    expect(chart.showDetails, isFalse);
    expect(chart.sectionAt(0, 'coro')?.repeat, 2);
    expect(chart.sectionAt(4, 'Puente'), isNull);
  });

  test('a folder narrows only the own library and survives clearing', () {
    final f = WorshipSongFilters.none.withFolder(3, 'Navidad').withKey('G');
    expect(f.toQuery(shared: false)['folder_id'], '3');
    expect(f.toQuery(shared: true).containsKey('folder_id'), isFalse);
    expect(f.cleared().folderId, 3);
    expect(f.cleared().key, isNull);
    expect(f.withArtist('Newton').toQuery(shared: false)['artist'], 'Newton');
  });

  group('saved songs', () {
    test('the saved library asks only for my saved songs', () async {
      final repo = FakeSongsRepository();
      final p = songsProvider(repo);
      await p.setLibrary(SongLibrary.saved);
      expect(repo.lastSaved, isTrue);
      expect(repo.lastScope, 'own');
      expect(p.library, SongLibrary.saved);
    });

    test('the heart saves at once and rolls back when it fails', () async {
      final repo = FakeSongsRepository();
      final p = songsProvider(repo);
      await p.load();
      await p.toggleFavorite(p.items.first);
      expect(p.items.first.isFavorite, isTrue);
      expect(repo.favorites, [(1, true)]);

      repo.favoriteError = const NetworkFailure();
      await p.toggleFavorite(p.items.first);
      expect(p.items.first.isFavorite, isTrue);
      expect(p.actionError, isNotNull);
    });

    test('unsaving in the saved library takes the song out', () async {
      final repo = FakeSongsRepository()..songs = [sampleSong.withFavorite(true)];
      final p = songsProvider(repo);
      await p.setLibrary(SongLibrary.saved);
      await p.toggleFavorite(p.items.first);
      expect(p.items, isEmpty);
    });

    test('folders load with the own library', () async {
      final p = songsProvider(FakeSongsRepository());
      await p.load();
      await Future<void>.delayed(Duration.zero);
      expect(p.folders.single.name, 'Navidad');
    });
  });

  test('song editors change the key for the whole team', () async {
    final repo = FakeSongsRepository();
    final p = chartProvider(repo);
    await p.load(1);
    await p.changeTeamKey('A');
    expect(repo.teamKeys, ['A']);
    await p.changeTeamKey('G'); // already the team key
    expect(repo.teamKeys, ['A']);
  });
}
