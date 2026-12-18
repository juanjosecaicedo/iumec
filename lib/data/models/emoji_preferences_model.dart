import '../../domain/entities/emoji_preferences.dart';

class EmojiPreferencesModel {
  static EmojiPreferences fromJson(Map<String, dynamic> json) {
    final recent = json['recent'];
    final tones = json['tones'];
    return EmojiPreferences(
      recent: recent is List ? recent.whereType<String>().toList() : const [],
      tones: tones is Map
          ? {
              for (final e in tones.entries)
                if (e.key is String && e.value is int) e.key as String: e.value as int,
            }
          : const {},
    );
  }

  static Map<String, dynamic> toJson(EmojiPreferences p) => {
    'recent': p.recent,
    'tones': p.tones,
  };
}
