import '../entities/emoji.dart';
import '../entities/emoji_preferences.dart';

abstract class EmojiRepository {
  List<Emoji> getCatalog();
  Future<EmojiPreferences> getPreferences();
  Future<void> savePreferences(EmojiPreferences preferences);
}
