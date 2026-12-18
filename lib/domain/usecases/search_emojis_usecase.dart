import 'package:injectable/injectable.dart';
import '../../core/utils/emoji_text.dart';
import '../entities/emoji.dart';

/// Emojis whose Spanish or English name or keywords contain every word typed,
/// accents and case ignored. Names that start with the text come first.
@lazySingleton
class SearchEmojisUseCase {
  const SearchEmojisUseCase();

  List<Emoji> call(List<Emoji> catalog, String query) {
    final terms = plainText(query).split(' ').where((t) => t.isNotEmpty).toList();
    if (terms.isEmpty) return const [];
    final hits = catalog
        .where((e) => terms.every((t) => e.words.contains(t)))
        .toList();
    final first = terms.first;
    bool starts(Emoji e) =>
        plainText(e.name).startsWith(first) || plainText(e.nameEn).startsWith(first);
    return [...hits.where(starts), ...hits.where((e) => !starts(e))];
  }
}
