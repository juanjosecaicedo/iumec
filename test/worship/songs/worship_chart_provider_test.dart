import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/domain/entities/worship_song_preferences.dart';
import 'fakes.dart';

void main() {
  test('loads chart, song and files', () async {
    final repo = FakeSongsRepository();
    final p = chartProvider(repo);
    await p.load(1);
    await Future<void>.delayed(Duration.zero);
    expect(p.chart!.title, 'Sublime gracia');
    expect(p.song!.tempo, 72);
    expect(repo.chartKeys, [null]);
  });

  test('planKey applies only without a personal key', () async {
    final repo = FakeSongsRepository();
    await chartProvider(repo).load(1, planKey: 'A');
    expect(repo.chartKeys, ['A']);

    final repo2 = FakeSongsRepository()
      ..prefs = const WorshipSongPreferences(capo: 0, key: 'D');
    await chartProvider(repo2).load(1, planKey: 'A');
    expect(repo2.chartKeys, [null]);
  });

  test('a planKey of another mode falls back to the original', () async {
    final repo = FakeSongsRepository()
      ..chartKeyError = const ValidationFailure('x');
    final p = chartProvider(repo);
    await p.load(1, planKey: 'Am');
    expect(p.chart, isNotNull);
    expect(repo.chartKeys, ['Am', null]);
  });

  test('setCapo saves the song preference and reloads', () async {
    final repo = FakeSongsRepository();
    final p = chartProvider(repo);
    await p.load(1);
    await p.setCapo(2);
    expect(repo.savedSongPrefs.single.capo, 2);
    expect(repo.savedSongPrefs.single.key, isNull);
    expect(p.chart!.capo, 2);
  });

  test('setKey stores the key unless it is the original', () async {
    final repo = FakeSongsRepository();
    final p = chartProvider(repo);
    await p.load(1);
    await p.setKey('A');
    expect(repo.savedSongPrefs.last.key, 'A');
    expect(p.chart!.soundingKey, 'A');
    await p.setKey('G');
    expect(repo.savedSongPrefs.last.key, isNull);
  });

  test('reading settings go to the member preferences', () async {
    final repo = FakeSongsRepository();
    final p = chartProvider(repo);
    await p.load(1);
    await p.setReading(notation: 'numbers', view: 'chords');
    final saved = repo.savedMemberPrefs.single;
    expect(saved.chordNotation, 'numbers');
    expect(saved.songView, 'chords');
    expect(saved.fontSize, 19);
  });

  test('reset deletes the song preferences', () async {
    final repo = FakeSongsRepository();
    final p = chartProvider(repo);
    await p.load(1);
    await p.resetSong();
    expect(repo.resets, 1);
  });
}
