import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../domain/entities/emoji.dart';
import '../../../domain/entities/emoji_preferences.dart';
import '../../models/emoji_preferences_model.dart';
import 'emoji_catalog_data.dart';

/// The emoji catalog shipped with the app and the picker's memory on the device.
@lazySingleton
class EmojiLocalDataSource {
  EmojiLocalDataSource();

  static const _key = 'emoji_picker_preferences';
  List<Emoji>? _catalog;

  List<Emoji> catalog() => _catalog ??= parseEmojiCatalog(emojiCatalogData);

  Future<EmojiPreferences> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const EmojiPreferences();
    try {
      return EmojiPreferencesModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const EmojiPreferences();
    }
  }

  Future<void> save(EmojiPreferences preferences) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(EmojiPreferencesModel.toJson(preferences)));
  }
}

/// Reads the generated catalog: per group, one emoji a line with tab separated
/// emoji, Spanish name, English name, search words and, optionally, its tones.
List<Emoji> parseEmojiCatalog(Map<String, String> data) => [
  for (final group in EmojiGroup.values)
    for (final line in (data[group.name] ?? '').split('\n'))
      if (line.trim().isNotEmpty) _parse(line, group),
].whereType<Emoji>().toList();

Emoji? _parse(String line, EmojiGroup group) {
  final f = line.split('\t');
  if (f.length < 4) return null;
  return Emoji(
    char: f[0],
    name: f[1],
    nameEn: f[2],
    words: f[3],
    group: group,
    tones: f.length > 4 ? f[4].split(',') : const [],
  );
}
