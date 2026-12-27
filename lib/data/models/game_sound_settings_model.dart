import '../../domain/entities/game_sound_settings.dart';

/// Saves the games' sound settings as JSON on the device; unknown values fall
/// back to defaults.
class GameSoundSettingsModel {
  static GameSoundSettings fromJson(Map<String, dynamic> json) {
    const defaults = GameSoundSettings();
    bool read(String key, bool fallback) => json[key] is bool ? json[key] as bool : fallback;
    return GameSoundSettings(
      effects: read('effects', defaults.effects),
      music: read('music', defaults.music),
      vibration: read('vibration', defaults.vibration),
    );
  }

  static Map<String, dynamic> toJson(GameSoundSettings s) => {
        'effects': s.effects,
        'music': s.music,
        'vibration': s.vibration,
      };
}
