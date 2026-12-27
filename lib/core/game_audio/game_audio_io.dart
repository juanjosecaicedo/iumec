import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'game_audio.dart';

GameAudio createGameAudio() => PooledGameAudio();

/// Android, iOS and desktop: each sound has its own pool of loaded players. It
/// follows the game volume and the silent switch, and never takes the audio
/// from music the member is already playing.
class PooledGameAudio implements GameAudio {
  final _pools = <String, Future<AudioPool>>{};
  AudioPlayer? _loop;

  /// Stops the sound of a sequence; null when none is playing.
  Future<void> Function()? _stopSolo;
  int _turn = 0;

  /// Longer than any effect: when its player goes back to the pool. Low
  /// latency players do not say when they end.
  static const _longest = Duration(milliseconds: 3200);

  static final _context = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
  );

  Source _source(String file) => AssetSource('sounds/$file.wav');

  Future<AudioPool> _pool(String file) => _pools[file] ??= AudioPool.create(
        source: _source(file),
        maxPlayers: 2,
        audioContext: _context,
        playerMode: PlayerMode.lowLatency,
      );

  @override
  Future<void> preload(Iterable<String> files) async {
    for (final file in files) {
      try {
        await _pool(file);
      } catch (_) {
        _pools.remove(file);
      }
    }
  }

  @override
  void play(String file) => unawaited(_play(file));

  /// A sound that cannot play never stops the game.
  Future<void> _play(String file) async {
    try {
      final stop = await (await _pool(file)).start();
      await Future<void>.delayed(_longest);
      await stop();
    } catch (_) {}
  }

  @override
  void playSolo(String file) {
    hush();
    unawaited(_startSolo(file, _turn));
  }

  Future<void> _startSolo(String file, int turn) async {
    try {
      final stop = await (await _pool(file)).start();
      // Another sound took its turn while this one was starting.
      if (turn != _turn) {
        await stop();
        return;
      }
      _stopSolo = stop;
      await Future<void>.delayed(_longest);
      if (turn == _turn) hush();
    } catch (_) {}
  }

  @override
  void hush() {
    _turn++;
    final stop = _stopSolo;
    _stopSolo = null;
    if (stop != null) unawaited(stop().catchError((_) {}));
  }

  @override
  void startLoop(String file) => unawaited(_startLoop(file));

  Future<void> _startLoop(String file) async {
    if (_loop != null) return;
    final player = _loop = AudioPlayer();
    try {
      await player.setReleaseMode(ReleaseMode.loop);
      await player.play(_source(file), ctx: _context);
      // Turned off while it was loading.
      if (_loop != player) await player.dispose();
    } catch (_) {}
  }

  @override
  void stopLoop() {
    final player = _loop;
    _loop = null;
    if (player != null) unawaited(player.dispose().catchError((_) {}));
  }
}
