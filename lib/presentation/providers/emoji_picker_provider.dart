import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/emoji.dart';
import '../../domain/entities/emoji_preferences.dart';
import '../../domain/usecases/get_emoji_catalog_usecase.dart';
import '../../domain/usecases/get_emoji_preferences_usecase.dart';
import '../../domain/usecases/save_emoji_preferences_usecase.dart';
import '../../domain/usecases/search_emojis_usecase.dart';
import 'safe_notifier_mixin.dart';

/// An emoji as the picker shows it: the catalog entry and the character to write.
typedef EmojiChoice = ({Emoji emoji, String char});

/// State of one chat's emoji picker: the tab (null is "frequently used"), the
/// search, and the recent emojis and skin tones kept on the device.
@injectable
class EmojiPickerProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetEmojiCatalogUseCase _catalog;
  final GetEmojiPreferencesUseCase _get;
  final SaveEmojiPreferencesUseCase _save;
  final SearchEmojisUseCase _search;

  EmojiPickerProvider(this._catalog, this._get, this._save, this._search);

  EmojiPreferences _prefs = const EmojiPreferences();
  EmojiGroup? _group = EmojiGroup.smileys;
  String _query = '';
  Map<String, Emoji>? _byChar;
  List<String> _recentShown = const [];

  EmojiGroup? get group => _group;
  String get query => _query;
  bool get searching => _query.trim().isNotEmpty;

  Future<void> load() async {
    try {
      _prefs = await _get();
    } catch (_) {}
    _recentShown = _prefs.recent;
    if (_prefs.recent.isNotEmpty) _group = null;
    notifyListeners();
  }

  void showGroup(EmojiGroup? group) {
    _group = group;
    if (group == null) _recentShown = _prefs.recent;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  int toneOf(Emoji emoji) => _prefs.tones[emoji.char] ?? 0;

  List<EmojiChoice> get choices {
    final all = _catalog();
    if (searching) return [for (final e in _search(all, _query)) _choice(e)];
    if (_group == null) {
      final map = _byChar ??= {
        for (final e in all) ...{e.char: e, for (final t in e.tones) t: e},
      };
      return [
        for (final c in _recentShown)
          if (map[c] != null) (emoji: map[c]!, char: c),
      ];
    }
    return [for (final e in all) if (e.group == _group) _choice(e)];
  }

  EmojiChoice _choice(Emoji e) => (emoji: e, char: e.withTone(toneOf(e)));

  /// Records [choice] as used and returns the character to write.
  String pick(EmojiChoice choice) {
    _remember(_prefs.used(choice.char));
    return choice.char;
  }

  /// Keeps [tone] for [emoji] from now on and returns it in that tone.
  String pickTone(Emoji emoji, int tone) {
    final char = emoji.withTone(tone);
    _remember(_prefs.withTone(emoji.char, tone).used(char));
    return char;
  }

  void _remember(EmojiPreferences next) {
    _prefs = next;
    notifyListeners();
    _save(next).catchError((_) {});
  }
}
