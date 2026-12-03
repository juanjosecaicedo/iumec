import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../domain/entities/metronome_settings.dart';
import '../../models/metronome_settings_model.dart';

/// The last metronome the member used, kept on the device.
@lazySingleton
class MetronomeLocalDataSource {
  const MetronomeLocalDataSource();

  static const _key = 'metronome_settings';

  Future<MetronomeSettings> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return MetronomeSettings.defaults();
    try {
      return MetronomeSettingsModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return MetronomeSettings.defaults();
    }
  }

  Future<void> save(MetronomeSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(MetronomeSettingsModel.toJson(settings)));
  }
}
