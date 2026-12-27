import 'game_audio_stub.dart'
    if (dart.library.js_interop) 'game_audio_web.dart'
    if (dart.library.io) 'game_audio_io.dart';

/// Plays the games' short sounds with as little delay as possible, over
/// whatever else is sounding on the device. Files are names in
/// `assets/sounds/`, without extension. The web uses the Web Audio API;
/// Android, iOS and desktop use pools of ready players.
abstract class GameAudio {
  factory GameAudio() => createGameAudio();

  /// Loads [files] so the first time they play is not late.
  Future<void> preload(Iterable<String> files);

  /// Plays [file] once; several can sound together.
  void play(String file);

  /// Plays [file] cutting short the last one played this way, so a sequence
  /// is heard one sound at a time.
  void playSolo(String file);

  /// Fades out the last [playSolo].
  void hush();

  /// Repeats [file] until [stopLoop].
  void startLoop(String file);

  void stopLoop();
}
