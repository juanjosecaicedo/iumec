import '../../domain/entities/metronome_settings.dart';

/// Saves the metronome as JSON on the device; unknown values fall back to defaults.
class MetronomeSettingsModel {
  static MetronomeSettings fromJson(Map<String, dynamic> json) {
    final defaults = MetronomeSettings.defaults();
    final meter = json['meter'] is String && MetronomeSettings.isValidMeter(json['meter'])
        ? json['meter'] as String
        : defaults.meter;
    final beats = MetronomeSettings.beatsOf(meter);
    final saved = json['accents'] is List ? json['accents'] as List : const [];
    final accents = [
      for (var i = 0; i < beats; i++)
        i < saved.length
            ? BeatAccent.values.asNameMap()[saved[i]] ?? BeatAccent.normal
            : MetronomeSettings.defaultAccents(beats)[i],
    ];
    return MetronomeSettings(
      bpm: (json['bpm'] as num?)?.toInt() ?? defaults.bpm,
      meter: meter,
      accents: accents,
      subdivision: (json['subdivision'] as num?)?.toInt() ?? 1,
      sound: MetronomeSound.values.asNameMap()[json['sound']] ?? defaults.sound,
    ).copyWith(); // clamps bpm and subdivision
  }

  static Map<String, dynamic> toJson(MetronomeSettings s) => {
    'bpm': s.bpm,
    'meter': s.meter,
    'accents': [for (final a in s.accents) a.name],
    'subdivision': s.subdivision,
    'sound': s.sound.name,
  };
}
