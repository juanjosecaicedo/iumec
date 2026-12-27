import 'package:flutter/services.dart';
import '../../../core/di/injection.dart';
import '../../../core/game_audio/game_sound.dart';
import '../../providers/game_sound_provider.dart';

/// What a move sounds and feels like, from any widget of the games. It does
/// nothing where the app's dependencies are not set up (widget tests).
abstract final class GameFeel {
  static GameSoundProvider? get sound => sl.isRegistered<GameSoundProvider>() ? sl<GameSoundProvider>() : null;

  static void play(GameSound sound, {int step = 0}) => GameFeel.sound?.play(sound, step: step);

  /// One sound of a sequence, never over the one before it.
  static void solo(GameSound sound, {int step = 0}) => GameFeel.sound?.playSolo(sound, step: step);

  static void hush() => GameFeel.sound?.hush();

  static bool get _vibrates => sound?.settings.vibration ?? true;

  /// A letter, an option.
  static void tick() {
    if (_vibrates) HapticFeedback.selectionClick();
  }

  static void light() {
    if (_vibrates) HapticFeedback.lightImpact();
  }

  /// A word found, a right answer.
  static void strong() {
    if (_vibrates) HapticFeedback.mediumImpact();
  }

  /// Something won: a division, a badge, a milestone.
  static void victory() {
    play(GameSound.victory);
    strong();
  }

  /// A reward lands in its place.
  static void reward() {
    play(GameSound.snap);
    tick();
  }
}
