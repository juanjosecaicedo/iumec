import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:injectable/injectable.dart';
import '../../core/game_audio/game_audio.dart';
import '../../core/game_audio/game_sound.dart';
import '../../domain/entities/game_sound_settings.dart';
import '../../domain/usecases/get_game_sound_settings_usecase.dart';
import '../../domain/usecases/save_game_sound_settings_usecase.dart';
import 'safe_notifier_mixin.dart';

/// Sound, music and vibration of the two games, with the member's choices.
/// One for the whole app, so the sounds are loaded only once.
@lazySingleton
class GameSoundProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetGameSoundSettingsUseCase _get;
  final SaveGameSoundSettingsUseCase _save;
  final GameAudio _audio;

  GameSoundProvider(this._get, this._save) : _audio = GameAudio() {
    ready = _load();
  }

  @visibleForTesting
  GameSoundProvider.withAudio(this._get, this._save, this._audio) {
    ready = _load();
  }

  /// Completes when the saved choices are known.
  late final Future<void> ready;
  GameSoundSettings _settings = const GameSoundSettings();

  /// Game screens open now: one may open before the last one closes.
  int _screens = 0;
  AppLifecycleListener? _lifecycle;

  GameSoundSettings get settings => _settings;

  Future<void> _load() async {
    try {
      _settings = await _get();
      notifyListeners();
      _updateMusic();
    } catch (_) {
      // The defaults stay.
    }
    unawaited(_audio.preload(GameSound.allFiles));
  }

  /// [step] picks the pitch of the sounds that go up (letters and stars).
  void play(GameSound sound, {int step = 0}) {
    if (_settings.effects) _audio.play(sound.file(step));
  }

  /// One sound of a sequence: it cuts the one before it.
  void playSolo(GameSound sound, {int step = 0}) {
    if (_settings.effects) _audio.playSolo(sound.file(step));
  }

  /// Silences a sequence that is left halfway.
  void hush() => _audio.hush();

  /// A level or question is on screen: the music may play.
  void enterGame() {
    _screens++;
    _lifecycle ??= AppLifecycleListener(onHide: _audio.stopLoop, onShow: _updateMusic);
    _updateMusic();
  }

  void leaveGame() {
    if (_screens > 0) _screens--;
    _updateMusic();
  }

  void _updateMusic() => _settings.music && _screens > 0 ? _audio.startLoop(GameSound.music) : _audio.stopLoop();

  void toggleEffects() => _change(_settings.copyWith(effects: !_settings.effects));

  void toggleVibration() => _change(_settings.copyWith(vibration: !_settings.vibration));

  void toggleMusic() {
    _change(_settings.copyWith(music: !_settings.music));
    _updateMusic();
  }

  void _change(GameSoundSettings settings) {
    _settings = settings;
    notifyListeners();
    unawaited(_save(settings).catchError((_) {}));
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }
}
