import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/game_audio/game_audio.dart';
import 'package:iumec/core/game_audio/game_sound.dart';
import 'package:iumec/data/models/game_sound_settings_model.dart';
import 'package:iumec/domain/entities/game_sound_settings.dart';
import 'package:iumec/domain/repositories/game_sound_repository.dart';
import 'package:iumec/domain/usecases/get_game_sound_settings_usecase.dart';
import 'package:iumec/domain/usecases/save_game_sound_settings_usecase.dart';
import 'package:iumec/presentation/providers/game_sound_provider.dart';

class _Audio implements GameAudio {
  final played = <String>[];
  String? loop;

  @override
  Future<void> preload(Iterable<String> files) async {}
  @override
  void play(String file) => played.add(file);
  @override
  void playSolo(String file) => played.add('solo $file');
  @override
  void hush() => played.add('hush');
  @override
  void startLoop(String file) => loop = file;
  @override
  void stopLoop() => loop = null;
}

class _Repository implements GameSoundRepository {
  GameSoundSettings saved = const GameSoundSettings();

  @override
  Future<GameSoundSettings> getSettings() async => saved;
  @override
  Future<void> saveSettings(GameSoundSettings settings) async => saved = settings;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every sound has its file', () {
    for (final file in [...GameSound.allFiles, GameSound.music]) {
      expect(File('assets/sounds/$file.wav').existsSync(), isTrue, reason: file);
    }
  });

  test('sounds that go up stay on their last note', () {
    expect(GameSound.letter.file(), 'letter_1');
    expect(GameSound.letter.file(30), 'letter_9');
    expect(GameSound.tap.file(4), 'tap');
  });

  test('unknown saved values fall back to the defaults', () {
    final settings = GameSoundSettingsModel.fromJson({'effects': false, 'music': 'yes'});
    expect((settings.effects, settings.music, settings.vibration), (false, false, true));
  });

  test('effects can be muted, and the choice is kept', () async {
    final audio = _Audio();
    final repository = _Repository();
    final provider = GameSoundProvider.withAudio(GetGameSoundSettingsUseCase(repository), SaveGameSoundSettingsUseCase(repository), audio);
    await provider.ready;

    provider.play(GameSound.tap);
    provider.toggleEffects();
    provider.play(GameSound.word);

    expect(audio.played, ['tap']);
    expect(repository.saved.effects, isFalse);
  });

  test('a sequence plays one sound at a time, and not when muted', () async {
    final audio = _Audio();
    final repository = _Repository();
    final provider = GameSoundProvider.withAudio(GetGameSoundSettingsUseCase(repository), SaveGameSoundSettingsUseCase(repository), audio);
    await provider.ready;

    provider.playSolo(GameSound.letter, step: 2);
    provider.hush();
    provider.toggleEffects();
    provider.playSolo(GameSound.correct);

    expect(audio.played, ['solo letter_3', 'hush']);
  });

  test('music starts off and only plays inside a game', () async {
    final audio = _Audio();
    final repository = _Repository();
    final provider = GameSoundProvider.withAudio(GetGameSoundSettingsUseCase(repository), SaveGameSoundSettingsUseCase(repository), audio);
    await provider.ready;

    provider.enterGame();
    expect(audio.loop, isNull);
    provider.toggleMusic();
    expect(audio.loop, GameSound.music);

    // The next question opens before the last one closes.
    provider.enterGame();
    provider.leaveGame();
    expect(audio.loop, GameSound.music);
    provider.leaveGame();
    expect(audio.loop, isNull);
    provider.dispose();
  });
}
