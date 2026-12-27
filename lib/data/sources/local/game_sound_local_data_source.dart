import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../domain/entities/game_sound_settings.dart';
import '../../models/game_sound_settings_model.dart';

/// The games' sound settings, kept on the device.
@lazySingleton
class GameSoundLocalDataSource {
  const GameSoundLocalDataSource();

  static const _key = 'game_sound_settings';

  Future<GameSoundSettings> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const GameSoundSettings();
    try {
      return GameSoundSettingsModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const GameSoundSettings();
    }
  }

  Future<void> save(GameSoundSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(GameSoundSettingsModel.toJson(settings)));
  }
}
