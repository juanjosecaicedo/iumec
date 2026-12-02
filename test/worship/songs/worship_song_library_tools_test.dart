import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/worship_song_folder.dart';
import 'package:iumec/domain/entities/worship_upload.dart';
import 'package:iumec/domain/usecases/add_worship_song_file_usecase.dart';
import 'package:iumec/domain/usecases/delete_worship_song_file_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_song_files_usecase.dart';
import 'package:iumec/domain/usecases/rename_worship_song_file_usecase.dart';
import 'package:iumec/presentation/providers/worship_song_files_provider.dart';
import 'fakes.dart';

WorshipUpload _file(String name) =>
    WorshipUpload(name: name, bytes: Uint8List.fromList([1, 2, 3]));

void main() {
  group('folders', () {
    test('creating and renaming reload the folders', () async {
      final repo = FakeSongsRepository();
      final p = songsProvider(repo);
      expect(await p.saveFolder(' Jóvenes '), isNull);
      await p.setFolder(const WorshipSongFolder(id: 3, name: 'Navidad'));
      expect(await p.saveFolder('Navidad 2026', id: 3), isNull);
      expect(repo.savedFolders, [('Jóvenes', null), ('Navidad 2026', 3)]);
      expect(p.filters.folderName, 'Navidad 2026');
    });

    test('deleting the folder being shown goes back to all songs', () async {
      final repo = FakeSongsRepository();
      final p = songsProvider(repo);
      await p.setFolder(repo.folders.first);
      expect(await p.deleteFolder(repo.folders.first), isNull);
      expect(p.filters.folderId, isNull);
      expect(p.folders, isEmpty);
    });

    test('imports go into the folder being shown', () async {
      final repo = FakeSongsRepository();
      final p = songsProvider(repo);
      await p.setFolder(repo.folders.first);
      final r = await p.importSongs([_file('a.cho'), _file('scan.pdf')]);
      expect(repo.lastImportFolder, 3);
      expect(r.imported, 1);
      expect(r.invalid, ['scan.pdf']);
    });
  });

  test('editors upload, link, rename and delete song files', () async {
    final repo = FakeSongsRepository();
    final p = WorshipSongFilesProvider(
      GetWorshipSongFilesUseCase(repo),
      AddWorshipSongFileUseCase(repo),
      RenameWorshipSongFileUseCase(repo),
      DeleteWorshipSongFileUseCase(repo),
    );
    await p.load(1);
    final before = p.files.length;
    expect(await p.upload([_file('guia.mp3')]), isTrue);
    expect(await p.addLink('Ensayo', 'https://example.com/v'), isTrue);
    expect(p.files.length, before + 2);
    expect(p.ofKind('link').single.name, 'Ensayo');

    final link = p.ofKind('link').single;
    await p.rename(link, 'Ensayo en vivo');
    expect(p.files.any((f) => f.name == 'Ensayo en vivo'), isTrue);
    await p.delete(p.files.last);
    expect(p.files.length, before + 1);
    expect(repo.uploads, ['guia.mp3', 'https://example.com/v']);
  });
}
