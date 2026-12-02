import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/presentation/providers/worship_songs_provider.dart';
import 'fakes.dart';

void main() {
  filterTests();
  test('loads the own library and switches to shared', () async {
    final repo = FakeSongsRepository();
    final p = songsProvider(repo);
    await p.load();
    expect(p.items.length, 1);
    expect(repo.lastScope, 'own');
    await p.setShared(true);
    expect(repo.lastScope, 'shared');
  });

  test('keeps the failure message when loading fails', () async {
    final repo = FakeSongsRepository()..listError = const NetworkFailure();
    final p = songsProvider(repo);
    await p.load();
    expect(p.error, isNotNull);
    expect(p.items, isEmpty);
  });

  test('silent refresh retains rows and keeps the loading state hidden', () async {
    final repo = FakeSongsRepository();
    final p = songsProvider(repo);
    await p.load();
    repo.listError = const NetworkFailure();

    await p.refreshSilently();

    expect(p.items, [sampleSong]);
    expect(p.loading, isFalse);
    expect(p.error, isNotNull);
  });

  test('search is trimmed and sent to the server', () async {
    final repo = FakeSongsRepository();
    final p = songsProvider(repo);
    await p.setSearch('  gracia ');
    expect(repo.lastSearch, 'gracia');
  });

  test('copy marks the song as in the library', () async {
    final p = songsProvider(FakeSongsRepository());
    expect(await p.copy(1), SongCopyResult.copied);
    expect(p.isInLibrary(1), isTrue);
  });

  test('409 with existing_song_id counts as already in the library', () async {
    final repo = FakeSongsRepository()
      ..copyError = const ConflictFailure('ya', body: {'existing_song_id': 9});
    final p = songsProvider(repo);
    expect(await p.copy(1), SongCopyResult.alreadyThere);
    expect(p.isInLibrary(1), isTrue);
    expect(p.actionError, isNull);
  });

  test('other copy failures keep their message', () async {
    final repo = FakeSongsRepository()..copyError = const ForbiddenFailure();
    final p = songsProvider(repo);
    expect(await p.copy(1), SongCopyResult.failed);
    expect(p.actionError, isNotNull);
    expect(p.isInLibrary(1), isFalse);
  });
}

void filterTests() {
  test('filters are sent with the search and loaded facets', () async {
    final repo = FakeSongsRepository();
    final p = songsProvider(repo);
    await p.load();
    await Future<void>.delayed(Duration.zero);
    expect(repo.facetScopes, ['own']);
    expect(p.facets.keys, ['C', 'G']);
    await p.setSearch('gracia');
    await p.setFilters(p.filters.withKey('G').withTempo(70, 90));
    expect(repo.lastSearch, 'gracia');
    expect(repo.lastFilters.key, 'G');
    expect(repo.lastFilters.tempoMax, 90);
    expect(p.hasFilters, isTrue);
  });

  test('switching library resets the filters and loads other facets', () async {
    final repo = FakeSongsRepository();
    final p = songsProvider(repo);
    await p.load();
    await p.setFilters(p.filters.withTheme('Gracia'));
    await p.setShared(true);
    await Future<void>.delayed(Duration.zero);
    expect(p.hasFilters, isFalse);
    expect(repo.lastFilters.isActive, isFalse);
    expect(repo.facetScopes, ['own', 'shared']);
    await p.setFilters(p.filters.withChurch(7, 'Norte'));
    expect(repo.lastFilters.churchId, 7);
    await p.clearFilters();
    expect(repo.lastFilters.isActive, isFalse);
  });
}
