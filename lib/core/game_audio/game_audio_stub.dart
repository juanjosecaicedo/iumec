import 'game_audio.dart';

GameAudio createGameAudio() => const SilentGameAudio();

/// No sound on platforms without a player.
class SilentGameAudio implements GameAudio {
  const SilentGameAudio();

  @override
  Future<void> preload(Iterable<String> files) async {}

  @override
  void play(String file) {}

  @override
  void startLoop(String file) {}

  @override
  void stopLoop() {}
}
