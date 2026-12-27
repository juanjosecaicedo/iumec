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
  void playSolo(String file) {}

  @override
  void hush() {}

  @override
  void startLoop(String file) {}

  @override
  void stopLoop() {}
}
