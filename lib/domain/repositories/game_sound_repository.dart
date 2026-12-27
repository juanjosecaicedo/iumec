import '../entities/game_sound_settings.dart';

abstract class GameSoundRepository {
  Future<GameSoundSettings> getSettings();
  Future<void> saveSettings(GameSoundSettings settings);
}
